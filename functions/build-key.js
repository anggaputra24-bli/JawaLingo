// Menyalin kunci jawaban dari materi aplikasi ke answer-key.json. Dijalankan sebelum emulator dan deploy.
const { readFileSync, writeFileSync } = require('node:fs');
const { join } = require('node:path');

const read = (name) =>
  JSON.parse(readFileSync(join(__dirname, '../assets/content', `${name}.json`), 'utf8'));
const questions = read('questions');

const key = read('missions').map(({ missionId, order, version }) => ({
  missionId,
  order,
  version,
  questions: Object.fromEntries(
    questions
      .filter((q) => q.missionId === missionId)
      .map((q) => [
        q.questionId,
        { options: q.options.map((o) => o.optionId), correctId: q.correctId },
      ]),
  ),
}));
writeFileSync(join(__dirname, 'answer-key.json'), JSON.stringify(key));
