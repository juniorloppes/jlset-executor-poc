// Estudo visual sintético: abre uma página local, mapeia campos e botões e navega a um site público. Sem dados reais.
import { chromium } from 'playwright';

const t0 = Date.now();
const browser = await chromium.launch({ args: ['--no-sandbox'] });
const page = await browser.newPage();
await page.setContent(`<html><body><h1>Tela sintética</h1>
<form><label>Nome <input name="nome"></label><label>Perfil <select name="perfil"><option>admin</option></select></label>
<button type="submit">Salvar</button></form><a href="/ajuda">Ajuda</a></body></html>`);
const campos = await page.evaluate(() => [...document.querySelectorAll('input,select,button,a[href]')].map((e) => ({ tag: e.tagName.toLowerCase(), nome: e.getAttribute('name') || e.innerText.trim() })));
console.log('campos mapeados:', JSON.stringify(campos));
await page.goto('https://example.com', { timeout: 30000 });
console.log('navegação pública:', await page.title());
const shot = await page.screenshot();
console.log('captura de tela:', shot.length, 'bytes');
console.log('chromium', browser.version(), '| tempo do teste:', ((Date.now() - t0) / 1000).toFixed(1), 's');
await browser.close();
