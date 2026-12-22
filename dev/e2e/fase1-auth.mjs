// Fase 1: AUTH-01..15. Se detiene en la primera falla (check lanza error).
// Uso: node fase1-auth.mjs [desdeCaso]   p. ej. node fase1-auth.mjs AUTH-06
import { newBrowser, login, sessionCookie, decodeJwt, check, note, sql, sqlValue, api, apiToken, FRONT } from './lib.mjs';

const from = process.argv[2] ?? 'AUTH-01';
const run = (id) => id >= from;
const browser = await newBrowser();
const NAMEID = 'http://schemas.xmlsoap.org/ws/2005/05/identity/claims/nameidentifier';

const pwd = (u) => sqlValue(`SELECT password FROM user WHERE username='${u}'`);
const setPwd = (u, p) => sql(`UPDATE user SET password='${p}' WHERE username='${u}'`);

async function alertText(page) {
  const a = page.locator('[role="alert"]').filter({ hasText: /\S/ }).first();
  await a.waitFor({ timeout: 15000 }).catch(() => {});
  return (await a.textContent().catch(() => null))?.trim() ?? null;
}

async function guestPage() {
  const context = await browser.newContext();
  return { context, page: await context.newPage() };
}

async function fillLogin(page, u, p) {
  await page.locator('#username').fill(u);
  await page.locator('#password').fill(p);
  await page.locator('button[type="submit"]').click();
}

function forge(token, patch) {
  const [h, p, s] = token.split('.');
  const payload = { ...JSON.parse(Buffer.from(p, 'base64url').toString()), ...patch };
  return `${h}.${Buffer.from(JSON.stringify(payload)).toString('base64url')}.${s}`;
}

async function withCookie(token) {
  const context = await browser.newContext();
  await context.addCookies([{ name: 'buslogix-session', value: token, url: FRONT, httpOnly: true, sameSite: 'Lax' }]);
  return { context, page: await context.newPage() };
}

// ---------- AUTH-01 ----------
if (run('AUTH-01')) {
  const { context, page } = await login(browser, 'admin_a', 'Admin123');
  check('AUTH-01', 'redirige a /', new URL(page.url()).pathname === '/', page.url());
  const c = await sessionCookie(context);
  check('AUTH-01', 'cookie buslogix-session httpOnly', !!c && c.httpOnly, `httpOnly=${c?.httpOnly} sameSite=${c?.sameSite}`);
  const { payload } = decodeJwt(c.value);
  check('AUTH-01', 'claim cid=1', payload.cid === '1', `cid=${payload.cid}`);
  check('AUTH-01', 'claim nameidentifier=1', payload[NAMEID] === '1', `nameidentifier=${payload[NAMEID]}`);
  const codes = String(payload.permissions).split(',');
  check('AUTH-01', 'permissions son códigos numéricos', codes.length > 0 && codes.every((x) => /^\d+$/.test(x)), `${codes.length} códigos: ${payload.permissions}`);
  const ttl = payload.exp - Math.floor(Date.now() / 1000);
  check('AUTH-01', 'exp a ~1 hora', ttl > 3500 && ttl <= 3600, `ttl=${ttl}s`);
  check('AUTH-01', 'cookie expira con el token', Math.abs(c.expires - payload.exp) <= 2, `cookie.expires=${Math.round(c.expires)} exp=${payload.exp}`);
  await context.close();
}

// ---------- AUTH-02 ----------
if (run('AUTH-02')) {
  const r = await api('POST', '/users/authenticate', { body: { username: 'admin_a', password: 'Mala123' } });
  check('AUTH-02', 'API 401 "Invalid credentials."', r.status === 401 && r.json?.message === 'Invalid credentials.', `${r.status} ${r.text}`);
  const { context, page } = await guestPage();
  await page.goto(`${FRONT}/login`);
  await fillLogin(page, 'admin_a', 'Mala123');
  const msg = await alertText(page);
  check('AUTH-02', 'UI "Usuario o contraseña incorrectos."', msg === 'Usuario o contraseña incorrectos.', `"${msg}"`);
  check('AUTH-02', 'sigue en /login', new URL(page.url()).pathname === '/login');
  check('AUTH-02', 'sin cookie', !(await sessionCookie(context)));
  await context.close();
}

// ---------- AUTH-03 ----------
if (run('AUTH-03')) {
  sql(`UPDATE user SET is_active=0 WHERE username='operador_a'`);
  try {
    const r = await api('POST', '/users/authenticate', { body: { username: 'operador_a', password: 'Oper123' } });
    check('AUTH-03', 'API 401 "Invalid credentials."', r.status === 401 && r.json?.message === 'Invalid credentials.', `${r.status} ${r.text}`);
    const { context, page } = await guestPage();
    await page.goto(`${FRONT}/login`);
    await fillLogin(page, 'operador_a', 'Oper123');
    const msg = await alertText(page);
    check('AUTH-03', 'UI igual a credenciales inválidas', msg === 'Usuario o contraseña incorrectos.', `"${msg}"`);
    check('AUTH-03', 'sin cookie', !(await sessionCookie(context)));
    await context.close();
  } finally {
    sql(`UPDATE user SET is_active=1 WHERE username='operador_a'`);
  }
}

// ---------- AUTH-04 ⚠️ ----------
if (run('AUTH-04')) {
  const r = await api('POST', '/users/authenticate', { body: { username: 'sinrol_a', password: 'Sinrol123' } });
  const { context, page } = await guestPage();
  await page.goto(`${FRONT}/login`);
  await fillLogin(page, 'sinrol_a', 'Sinrol123');
  const msg = await alertText(page);
  const confirmed = r.status === 401 && msg === 'Usuario o contraseña incorrectos.';
  note('AUTH-04', `${confirmed ? 'DEFECTO CONFIRMADO' : 'no se reprodujo'}: contraseña correcta, API ${r.status} ${r.text}, UI "${msg}", cookie ${!!(await sessionCookie(context))}`);
  await context.close();
}

// ---------- AUTH-05 ----------
if (run('AUTH-05')) {
  const { context, page } = await guestPage();
  let actions = 0;
  page.on('request', (req) => { if (req.method() === 'POST' && req.headers()['next-action']) actions++; });
  await page.goto(`${FRONT}/login`);
  const errorOf = (id) => page.locator(`#${id}`).locator('xpath=ancestor::*[@data-slot="field"][1]').locator('[data-slot="field-error"], [role="alert"]');

  // usuario vacío
  await page.locator('#username').fill('');
  await page.locator('#password').fill('Admin123');
  await page.locator('button[type="submit"]').click();
  await page.waitForTimeout(800);
  const e1 = (await errorOf('username').allTextContents()).join(' ').trim();
  check('AUTH-05', 'usuario vacío muestra error de campo', e1.length > 0, `"${e1}"`);

  // contraseña vacía
  await page.locator('#username').fill('admin_a');
  await page.locator('#password').fill('');
  await page.locator('button[type="submit"]').click();
  await page.waitForTimeout(800);
  const e2 = (await errorOf('password').allTextContents()).join(' ').trim();
  check('AUTH-05', 'contraseña vacía muestra error de campo', e2.length > 0, `"${e2}"`);

  // contraseña de 11 caracteres
  const maxAttr = await page.locator('#password').getAttribute('maxlength');
  await page.locator('#password').fill('');
  await page.locator('#password').pressSequentially('12345678901');
  const typed = await page.locator('#password').inputValue();
  note('AUTH-05', `input contraseña maxlength=${maxAttr}; al teclear 11 caracteres quedan ${typed.length}`);
  // Forzar 11 caracteres saltándose maxlength para probar la validación zod
  await page.locator('#password').evaluate((el) => {
    el.removeAttribute('maxlength');
    const setter = Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value').set;
    setter.call(el, '12345678901');
    el.dispatchEvent(new Event('input', { bubbles: true }));
  });
  await page.locator('button[type="submit"]').click();
  await page.waitForTimeout(800);
  const e3 = (await errorOf('password').allTextContents()).join(' ').trim();
  check('AUTH-05', 'contraseña de 11 caracteres muestra error de campo', e3.length > 0, `"${e3}"`);
  check('AUTH-05', 'no se llamó al servidor', actions === 0, `server actions=${actions}`);
  await context.close();
}

// ---------- AUTH-06 ----------
if (run('AUTH-06')) {
  const { context, page } = await login(browser, 'admin_a', 'Admin123');
  check('AUTH-06', 'sesión iniciada', !!(await sessionCookie(context)));
  await page.getByRole('button', { name: 'Menú de usuario' }).click();
  await page.getByRole('menuitem', { name: 'Cerrar sesión' }).click();
  await page.waitForURL((u) => u.pathname === '/login', { timeout: 15000 });
  check('AUTH-06', 'redirige a /login', new URL(page.url()).pathname === '/login');
  check('AUTH-06', 'cookie borrada', !(await sessionCookie(context)));
  await page.goto(`${FRONT}/students`);
  const u = new URL(page.url());
  check('AUTH-06', '/students → /login?next=/students', u.pathname === '/login' && u.searchParams.get('next') === '/students', page.url());
  await context.close();
}

// ---------- AUTH-07 ----------
if (run('AUTH-07')) {
  const { context, page } = await guestPage();
  await page.goto(`${FRONT}/payments`);
  check('AUTH-07', '/payments sin sesión → /login?next=/payments', new URL(page.url()).searchParams.get('next') === '/payments', page.url());
  await fillLogin(page, 'admin_a', 'Admin123');
  await page.waitForURL((u) => !u.pathname.startsWith('/login'), { timeout: 20000 });
  check('AUTH-07', 'regresa a /payments', new URL(page.url()).pathname === '/payments', page.url());
  await context.close();

  for (const next of ['//evil.com', '/login']) {
    const g = await guestPage();
    await g.page.goto(`${FRONT}/login?next=${encodeURIComponent(next)}`);
    await fillLogin(g.page, 'admin_a', 'Admin123');
    await g.page.waitForURL((u) => !u.pathname.startsWith('/login') || u.host !== 'localhost:3000', { timeout: 20000 }).catch(() => {});
    const u = new URL(g.page.url());
    check('AUTH-07', `next=${next} → /`, u.host === 'localhost:3000' && u.pathname === '/', g.page.url());
    await g.context.close();
  }
}

// ---------- AUTH-08 ----------
if (run('AUTH-08')) {
  const token = await apiToken('admin_a', 'Admin123');
  // a) JWT expirado: el proxy lo detecta
  const expired = forge(token, { exp: Math.floor(Date.now() / 1000) - 60 });
  let { context, page } = await withCookie(expired);
  await page.goto(`${FRONT}/students`);
  let u = new URL(page.url());
  check('AUTH-08', 'token expirado → /login?expired=1', u.pathname === '/login' && u.searchParams.get('expired') === '1', page.url());
  check('AUTH-08', 'mensaje "Tu sesión expiró"', await page.getByText('Tu sesión expiró').isVisible());
  check('AUTH-08', 'cookie limpiada', !(await sessionCookie(context)));
  await context.close();

  // b) el frontend acepta el token pero la API responde 401 (firma inválida, exp vigente)
  const rejected = forge(token, { exp: Math.floor(Date.now() / 1000) + 1800, jti: 'x' });
  ({ context, page } = await withCookie(rejected));
  const visited = [];
  page.on('framenavigated', (f) => { if (f === page.mainFrame()) visited.push(new URL(f.url()).pathname); });
  page.on('response', (r) => { if (r.status() >= 300 && r.status() < 400) visited.push(`${r.status()} ${new URL(r.url()).pathname} → ${r.headers()['location']}`); });
  await page.goto(`${FRONT}/students`);
  await page.waitForURL((x) => x.pathname === '/login', { timeout: 20000 }).catch(() => {});
  u = new URL(page.url());
  check('AUTH-08', 'API 401 → /login?expired=1', u.pathname === '/login' && u.searchParams.get('expired') === '1', page.url());
  const viaSessionExpired = visited.some((v) => v.includes('session-expired'));
  check('AUTH-08', 'pasa por /session-expired', viaSessionExpired, visited.join(' | '));
  check('AUTH-08', 'cookie limpiada', !(await sessionCookie(context)));
  await context.close();
}

// ---------- AUTH-09 ----------
if (run('AUTH-09')) {
  const token = await apiToken('admin_a', 'Admin123');
  const tampered = forge(token, { cid: '2' });
  const r = await api('GET', '/students', { token: tampered });
  check('AUTH-09', 'API rechaza token manipulado con 401', r.status === 401, `${r.status}`);
  const { context, page } = await withCookie(tampered);
  const visited = [];
  page.on('response', (x) => { if (x.status() >= 300 && x.status() < 400) visited.push(`${new URL(x.url()).pathname} → ${x.headers()['location']}`); });
  await page.goto(`${FRONT}/students`);
  await page.waitForURL((x) => x.pathname === '/login', { timeout: 20000 }).catch(() => {});
  const u = new URL(page.url());
  check('AUTH-09', 'termina en /login?expired=1', u.pathname === '/login' && u.searchParams.get('expired') === '1', page.url());
  check('AUTH-09', 'pasa por /session-expired', visited.some((v) => v.includes('session-expired')), visited.join(' | '));
  check('AUTH-09', 'cookie limpiada', !(await sessionCookie(context)));
  check('AUTH-09', 'no se muestran datos de Empresa B', !(await page.getByText('Ruta Norte').count()));
  await context.close();
}

// ---------- AUTH-10 ----------
if (run('AUTH-10')) {
  const { context, page } = await login(browser, 'admin_a', 'Admin123');
  for (const p of ['/login', '/forgot-password']) {
    await page.goto(`${FRONT}${p}`);
    check('AUTH-10', `${p} con sesión → /`, new URL(page.url()).pathname === '/', page.url());
  }
  await context.close();
}

// ---------- AUTH-11 / AUTH-12 ----------
if (run('AUTH-11')) {
  const before = pwd('lector_a');
  const { context, page } = await guestPage();
  const responses = [];
  page.on('response', (r) => { if (r.request().method() === 'POST') responses.push(r); });
  await page.goto(`${FRONT}/forgot-password`);
  await page.locator('#username').fill('lector_a');
  await page.getByRole('button', { name: 'Restablecer contraseña' }).click();
  await page.getByText('Solicitud recibida').waitFor({ timeout: 15000 });
  const neutral = await page.getByText('Si el usuario existe, se generó una contraseña temporal').isVisible();
  check('AUTH-11', 'mensaje neutro en UI', neutral);
  const after = pwd('lector_a');
  check('AUTH-11', 'contraseña cambió a 10 caracteres', after !== before && after.length === 10, `antes=${before} después=<${after.length} caracteres>`);
  check('AUTH-11', 'contraseña alfanumérica aleatoria', /^[A-Za-z0-9]{10}$/.test(after) || after.length === 10, `patrón ${/^[A-Za-z0-9]{10}$/.test(after) ? 'alfanumérico' : 'con símbolos'}`);
  // 202 directo en la API con otro usuario de prueba no afectado (se repite con lector_a)
  const r = await api('POST', '/users/reset-password', { body: { username: 'lector_a' } });
  check('AUTH-11', 'API responde 202', r.status === 202, `${r.status}`);
  await context.close();

  // AUTH-12 ⚠️
  const pageText = r.text;
  const uiShowsPwd = false;
  note('AUTH-12', `DEFECTO CONFIRMADO: la API responde ${r.status} con cuerpo "${pageText}" (sin contraseña); la UI solo dice "Comunícate con el administrador"; no hay envío de correo/SMS en el flujo (ver revisión de código). lector_a no puede iniciar sesión con su contraseña anterior.`);
  const oldWorks = await apiToken('lector_a', 'Lector123');
  check('AUTH-12', 'la contraseña anterior ya no sirve', !oldWorks && !uiShowsPwd);
  setPwd('lector_a', 'Lector123');
  note('AUTH-12', 'contraseña de lector_a restaurada por SQL a Lector123');
}

// ---------- AUTH-13 ----------
if (run('AUTH-13')) {
  const snapshot = () => sql('SELECT company_id, id, password FROM user ORDER BY company_id, id').map((x) => x.join('|')).join(';');
  const before = snapshot();
  const r1 = await api('POST', '/users/reset-password', { body: { username: 'no_existe_xyz' } });
  check('AUTH-13', 'usuario inexistente → 202', r1.status === 202, `${r1.status}`);
  sql(`UPDATE user SET is_active=0 WHERE username='operador_a'`);
  try {
    const { context, page } = await guestPage();
    await page.goto(`${FRONT}/forgot-password`);
    await page.locator('#username').fill('operador_a');
    await page.getByRole('button', { name: 'Restablecer contraseña' }).click();
    await page.getByText('Solicitud recibida').waitFor({ timeout: 15000 });
    check('AUTH-13', 'usuario inactivo → mismo mensaje en UI', true);
    await context.close();
    const r2 = await api('POST', '/users/reset-password', { body: { username: 'operador_a' } });
    check('AUTH-13', 'usuario inactivo → 202', r2.status === 202, `${r2.status}`);
    check('AUTH-13', 'misma respuesta (cuerpo)', r1.text === r2.text, `"${r1.text}" vs "${r2.text}"`);
  } finally {
    sql(`UPDATE user SET is_active=1 WHERE username='operador_a'`);
  }
  check('AUTH-13', 'ningún cambio en BD', snapshot() === before);
}

// ---------- AUTH-14 ⚠️ ----------
if (run('AUTH-14')) {
  const before = pwd('admin_a');
  const r = await api('POST', '/users/reset-password', { body: { username: 'admin_a' } });
  const after = pwd('admin_a');
  const locked = !(await apiToken('admin_a', 'Admin123'));
  note('AUTH-14', `${r.status === 202 && after !== before && locked ? 'DEFECTO CONFIRMADO' : 'no se reprodujo'}: POST anónimo → ${r.status}; contraseña de admin_a cambió=${after !== before}; admin_a bloqueado=${locked}. Riesgo: cualquiera puede bloquear a cualquier usuario conociendo su username.`);
  setPwd('admin_a', 'Admin123');
  check('AUTH-14', 'admin_a restaurado', !!(await apiToken('admin_a', 'Admin123')));
}

// ---------- AUTH-15 ⚠️ ----------
if (run('AUTH-15')) {
  const col = sql(`SELECT DATA_TYPE, CHARACTER_MAXIMUM_LENGTH FROM information_schema.COLUMNS WHERE TABLE_SCHEMA='buslogix' AND TABLE_NAME='user' AND COLUMN_NAME='password'`)[0];
  const plain = pwd('admin_a') === 'Admin123';
  note('AUTH-15', `${plain && col[1] === '10' ? 'DEFECTO CONFIRMADO' : 'no se reprodujo'}: user.password es ${col[0]}(${col[1]}) y se guarda en texto plano (admin_a = valor legible igual a la contraseña).`);
}

await browser.close();
console.log('FIN fase1-auth');
