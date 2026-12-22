import { newBrowser, login, FRONT } from './lib.mjs';
const b = await newBrowser();
const { page } = await login(b, 'operador_a', 'Oper123');
await page.goto(`${FRONT}/settings/critical-users`);
await page.waitForLoadState('networkidle');
console.log((await page.locator('main').innerText()).slice(0, 800));
await page.screenshot({ path: 'crit03.png' });
await b.close();
