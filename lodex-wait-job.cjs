const { io } = require("socket.io-client");
const fs = require("node:fs");

const [url, tenant, readyFile, timeoutArg] = process.argv.slice(2);
const timeout = Number(timeoutArg || 7200);

if (!url || !tenant || !readyFile ||
    !Number.isFinite(timeout) || timeout <= 0) {
    console.error("Paramètres de surveillance invalides.");
    process.exit(1);
}

const startedAt = Date.now();

let started = false;
let finished = false;
let phase = "En attente du lancement de l'import";
let lastEvent = "";

const socket = io(url, {
    autoConnect: false,
    reconnection: false,
    timeout: 10000
});

function elapsed() {
    const seconds = Math.floor((Date.now() - startedAt) / 1000);

    return [
        Math.floor(seconds / 3600),
        Math.floor(seconds / 60) % 60,
        seconds % 60
    ].map(n => String(n).padStart(2, "0")).join(":");
}

function display() {
    process.stdout.write(
        "\r\x1b[2K" + phase + " — " + elapsed()
    );
}

function finish(code, message) {
    if (finished) return;

    finished = true;

    clearInterval(clock);
    clearTimeout(deadline);

    process.stdout.write("\r\x1b[2K");

    console.log(message);
    console.log("Durée : " + elapsed());

    socket.removeAllListeners();
    socket.close();

    process.exit(code);
}

const clock = setInterval(display, 1000);

const deadline = setTimeout(() => {
    finish(1, "✗ Délai maximal d'attente dépassé.");
}, timeout * 1000);

socket.on("connect", () => {
    console.log("✓ Connexion au serveur établie.");
    fs.writeFileSync(readyFile, "ready");
});

socket.onAny((event, data) => {
    if (!data || typeof data !== "object") return;

    if (event.endsWith(`_${tenant}-progress`) &&
        data.type === "import") {

        switch (data.status) {
            case "UPLOADING_DATASET":
                phase = "Transfert du fichier";

                if (typeof data.progress === "number") {
                    phase += ` : ${data.progress} %`;
                }
                break;

            case "SAVING_DATASET":
                phase = "Enregistrement des données";

                if (typeof data.progress === "number") {
                    phase += ` : ${data.progress} lignes`;
                }
                break;

            case "INDEXATION":
                phase = "Indexation des données";
                break;

            case "PENDING":
                phase = "Finalisation de l'import";
                break;

            default:
                phase = "Traitement des données";
        }

        if (phase !== lastEvent) {
            display();
            lastEvent = phase;
        }
    }

    if (!event.endsWith(`_${tenant}-import`)) return;

    if (data.isImporting === true) {
        started = true;
        phase = "Import des données en cours";
        display();
        return;
    }

    if (data.isImporting === false && started) {
        if (data.success === true) {
            finish(0, "✓ Import terminé avec succès !");
        } else {
            const details = [
                data.message,
                data.apiMessage,
                data.detail
            ].filter(Boolean).join("\n");

            finish(
                1,
                "✗ Import échoué ou annulé.\n" + details
            );
        }
    }
});

socket.on("connect_error", error => {
    finish(1, "✗ Erreur de connexion : " + error.message);
});

socket.on("disconnect", reason => {
    finish(1, "✗ Connexion interrompue : " + reason);
});

process.on("SIGTERM", () => {
    finish(1, "Surveillance interrompue.");
});

process.on("SIGINT", () => {
    finish(1, "Surveillance interrompue.");
});

socket.connect();
