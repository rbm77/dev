// SETUP-02: login en el frontend con cada usuario base.
import { newBrowser, login, sessionCookie, check, note, sql } from './lib.mjs';

console.log(sql('SELECT company_id, id, username, is_active, role_id FROM user ORDER BY company_id, id').map((r) => r.join(' | ')).join('\n'));

const browser = await newBrowser();
const users = [
  ['admin_a', 'Admin123', true],
  ['operador_a', 'Oper123', true],
  ['lector_a', 'Lector123', true],
  ['sinrol_a', 'Sinrol123', false], // AUTH-04 ⚠️: rol sin permisos no obtiene token
  ['admin_b', 'AdminB123', true],
];
for (const [u, p, expectOk] of users) {
  const { context, page } = await login(browser, u, p);
  const cookie = await sessionCookie(context);
  const url = new URL(page.url());
  if (expectOk) {
    check('SETUP-02', `login ${u}`, url.pathname === '/' && !!cookie, `URL ${url.pathname}, cookie ${!!cookie}`);
  } else {
    const alert = await page.locator('[role="alert"]').first().textContent().catch(() => null);
    note('SETUP-02', `login ${u} rechazado como se anticipa en AUTH-04: URL ${url.pathname}, cookie ${!!cookie}, alerta "${alert}"`);
  }
  await context.close();
}
await browser.close();
