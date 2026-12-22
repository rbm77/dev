// Fase 0: prueba de humo de la cadena navegador -> frontend -> backend -> MySQL.
import { chromium } from 'playwright';

const browser = await chromium.launch();
const page = await browser.newPage();
await page.goto('http://localhost:3000/login');
const inputs = page.locator('input');
console.log('inputs en /login:', await inputs.count());
await inputs.nth(0).fill('admin_a');
await page.locator('input[type="password"]').fill('Admin123');
await page.locator('button[type="submit"]').click();
await page.waitForURL((u) => !u.pathname.startsWith('/login'), { timeout: 30000 }).catch(() => {});
console.log('URL tras login:', page.url());
const cookies = await page.context().cookies();
console.log('cookie buslogix-session:', cookies.some((c) => c.name === 'buslogix-session'));
await page.screenshot({ path: 'screenshots/fase0-home.png', fullPage: true });
await browser.close();
