import * as admin from "firebase-admin";
import { faker } from "@faker-js/faker";

// eslint-disable-next-line @typescript-eslint/no-var-requires
const serviceAccount = require("../service-account-key.json");

admin.initializeApp({
    credential: admin.credential.cert(serviceAccount),
});

const db = admin.firestore();

// MUDANÇA 1: Criamos uma interface para definir o "formato" de um usuário.
// Isso ajuda o TypeScript a entender nosso objeto.
interface MockUser {
    uid: string;
    name: string;
    email: string;
    referralCode: string;
    points: number;
    referralsCount: number;
    referredBy: string | null;
}

/**
 * Gera usuários fakes e simula um padrão de indicações.
 */
async function populateDatabase() {
    console.log("Iniciando a população do banco de dados...");
    const userCount = 50;

    // MUDANÇA 2: Dizemos ao TypeScript que o array "users" conterá objetos do tipo "MockUser".
    const users: MockUser[] = [];

    // 1. Gerar a base de usuários
    for (let i = 0; i < userCount; i++) {
        const name = faker.person.firstName();
        const uid = faker.string.uuid();
        users.push({
            uid: uid,
            name: name,
            email: faker.internet.email({ firstName: name }),
            referralCode: `${name.toUpperCase().substring(0, 4)}${uid.substring(0, 4)}`,
            points: 0,
            referralsCount: 0,
            referredBy: null, // O valor inicial continua sendo null
        });
    }

    // 2. Simular indicações
    for (let i = 0; i < userCount * 0.4; i++) {
        const referredUserIndex = faker.number.int({ min: 1, max: userCount - 1 });
        const referrerIndex = faker.number.int({ min: 0, max: referredUserIndex - 1 });

        if (users[referredUserIndex].referredBy === null) {
            const referrer = users[referrerIndex];
            // AGORA ISTO É VÁLIDO, pois MockUser permite 'string' em 'referredBy'
            users[referredUserIndex].referredBy = referrer.uid;

            users[referredUserIndex].points += 50;
            referrer.points += 100;
            referrer.referralsCount += 1;
        }
    }

    // 3. Salvar tudo no Firestore usando Batched Writes
    const batch = db.batch();
    users.forEach((user) => {
        const userRef = db.collection("users").doc(user.uid);
        batch.set(userRef, user);
    });

    await batch.commit();
    console.log(`✅ Sucesso! ${userCount} usuários foram criados/atualizados.`);
}

populateDatabase().catch((error) => {
    console.error("❌ Erro ao popular o banco de dados:", error);
});