// Utilidades compartidas para los scripts E2E de Buslogix.
import { chromium } from 'playwright';
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';

export const FRONT = 'http://localhost:3000';
export const API = 'https://localhost:7108';
const MYSQL = 'C:\\Program Files\\MySQL\\MySQL Server 8.0\\bin\\mysql.exe';
const LOG_DIR = 'c:\\Workspace\\dev\\Backend\\Buslogix\\Buslogix\\Logs';

// Ejecuta SQL y devuelve filas como arreglos de strings (sin encabezado).
export function sql(query) {
  const out = execFileSync(MYSQL, ['-uroot', '-p1234', '-N', '-B', 'buslogix', '-e', query], {
    encoding: 'utf8',
    stdio: ['ignore', 'pipe', 'ignore'],
  });
  return out.split(/\r?\n/).filter((l) => l.length).map((l) => l.split('\t'));
}

// Primer valor de la primera fila.
export function sqlValue(query) {
  const rows = sql(query);
  return rows.length ? rows[0][0] : null;
}

export async function newBrowser() {
  return chromium.launch();
}

export async function login(browser, username, password) {
  const context = await browser.newContext();
  const page = await context.newPage();
  await page.goto(`${FRONT}/login`);
  await page.locator('#username').fill(username);
  await page.locator('#password').fill(password);
  await page.locator('button[type="submit"]').click();
  await page.waitForURL((u) => !u.pathname.startsWith('/login'), { timeout: 20000 }).catch(() => {});
  return { context, page };
}

export async function sessionCookie(context) {
  return (await context.cookies()).find((c) => c.name === 'buslogix-session');
}

export function decodeJwt(token) {
  const [h, p] = token.split('.');
  return {
    header: JSON.parse(Buffer.from(h, 'base64url').toString()),
    payload: JSON.parse(Buffer.from(p, 'base64url').toString()),
  };
}

// Llamada directa a la API (para los casos que el documento pide por API).
export async function api(method, path, { token, body, headers = {} } = {}) {
  const h = { ...headers };
  if (token) h.Authorization = `Bearer ${token}`;
  if (body !== undefined) h['Content-Type'] = 'application/json';
  const res = await fetch(`${API}${path}`, {
    method,
    headers: h,
    body: body === undefined ? undefined : typeof body === 'string' ? body : JSON.stringify(body),
    redirect: 'manual',
  });
  const text = await res.text();
  let json = null;
  try { json = text ? JSON.parse(text) : null; } catch { /* no JSON */ }
  return { status: res.status, text, json };
}

export async function apiToken(username, password) {
  const r = await api('POST', '/users/authenticate', { body: { username, password } });
  return r.json?.authenticationToken ?? null;
}

// Líneas del log de hoy que contienen el texto.
export function logLines(contains, since = 0) {
  const d = new Date();
  const name = `buslogix-${d.getFullYear()}${String(d.getMonth() + 1).padStart(2, '0')}${String(d.getDate()).padStart(2, '0')}.log`;
  const file = `${LOG_DIR}\\${name}`;
  if (!fs.existsSync(file)) return [];
  const lines = fs.readFileSync(file, 'utf8').split(/\r?\n/);
  return lines.slice(since).filter((l) => l.includes(contains));
}

export function logLength() {
  const d = new Date();
  const name = `buslogix-${d.getFullYear()}${String(d.getMonth() + 1).padStart(2, '0')}${String(d.getDate()).padStart(2, '0')}.log`;
  const file = `${LOG_DIR}\\${name}`;
  return fs.existsSync(file) ? fs.readFileSync(file, 'utf8').split(/\r?\n/).length : 0;
}

// Registro de resultados: imprime y acumula; si algo falla lanza error y detiene el script.
export function check(caseId, label, condition, detail = '') {
  const tag = condition ? 'OK ' : 'FALLA';
  console.log(`[${caseId}] ${tag} ${label}${detail ? ' — ' + detail : ''}`);
  if (!condition) {
    throw new Error(`${caseId} falló: ${label} ${detail}`);
  }
}

export function note(caseId, text) {
  console.log(`[${caseId}] NOTA ${text}`);
}

export const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
