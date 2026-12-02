// Build sintético REAL: gera um artefato a partir de dados determinísticos e confere a integridade (sem dados reais).
import { createHash } from 'node:crypto';
import { mkdirSync, writeFileSync, readFileSync } from 'node:fs';
const t0 = Date.now();
mkdirSync('dist', { recursive: true });
const rows = Array.from({ length: 200_000 }, (_, i) => `${i},${(i * 2654435761) % 1000003}`).join('\n');
writeFileSync('dist/dados.csv', rows);
const h = createHash('sha256').update(readFileSync('dist/dados.csv')).digest('hex');
writeFileSync('dist/manifesto.json', JSON.stringify({ linhas: 200000, sha256: h, node: process.version }));
console.log(`build ok: 200000 linhas, sha256 ${h.slice(0, 12)}…, ${Date.now() - t0} ms, node ${process.version}`);
