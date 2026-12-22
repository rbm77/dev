// Fase 2 — CRIT-01..08. Uso: node fase2-crit.mjs [CRIT-xx inicial]
import { newBrowser, login, check, note, sql, sqlValue, api, apiToken, logLength, logLines, sleep, FRONT } from './lib.mjs';
import { toast, anyToast, createVehicleUI, deleteFromDetail } from './ui.mjs';

const FORBIDDEN_MSG = 'Algunas operaciones requieren un usuario de proceso crítico';
const browser = await newBrowser();
const crit = () => sql('SELECT user_id FROM critical_process_user WHERE company_id=1 ORDER BY user_id').map((r) => r[0]).join(',');
const PAGE = `${FRONT}/settings/critical-users`;
const listed = async (page) => (await page.locator('ul li span.truncate').allInnerTexts()).map((t) => t.trim());

async function addCritical(page, query, label) {
  await page.getByRole('combobox', { name: 'Agregar usuario' }).click();
  await page.getByPlaceholder('Nombre, apellido o identificación').fill(query);
  await page.getByRole('option', { name: new RegExp(label) }).first().click();
}
async function saveList(page) {
  await page.getByRole('button', { name: 'Guardar lista' }).click();
  return anyToast(page);
}
const vehicleBody = (plate) => ({ licensePlate: plate, make: 'Isuzu', model: 'Elf', manufactureYear: 2019, capacity: 15, mileage: 10, acquisitionDate: '2022-05-01', isActive: true });

const cases = {
  async 'CRIT-01'() {
    const { context, page } = await login(browser, 'admin_a', 'Admin123');
    await page.goto(PAGE);
    const ui = await listed(page);
    const db = sql('SELECT CONCAT(p.name," ",p.last_name) FROM critical_process_user c JOIN personal_data p ON p.company_id=c.company_id AND p.id=c.user_id WHERE c.company_id=1 ORDER BY c.user_id').map((r) => r[0]);
    check('CRIT-01', 'la lista de la UI coincide con critical_process_user + personal_data', ui.join('|') === db.join('|'), `UI [${ui}] BD [${db}]`);
    check('CRIT-01', 'contador "Usuarios autorizados (1)"', await page.getByText(`Usuarios autorizados (${db.length})`).isVisible());
    await context.close();
  },

  async 'CRIT-02'() {
    const { context, page } = await login(browser, 'admin_a', 'Admin123');
    await page.goto(PAGE);
    await addCritical(page, 'Oscar', 'Oscar Operador');
    let since = logLength() - 1;
    let msg = await saveList(page);
    check('CRIT-02', 'agregar operador_a → toast de éxito', msg?.includes('Lista de usuarios de proceso crítico actualizada.'), msg);
    check('CRIT-02', 'BD: críticos 1 y 2', crit() === '1,2', crit());
    await sleep(500);
    check('CRIT-02', 'log Warning del cambio', logLines('Critical process: updating critical process users by user 1 (company 1).', since).some((l) => l.includes('[WRN]')));

    const op = await login(browser, 'operador_a', 'Oper123');
    await createVehicleUI(op.page, 'CRIT-021');
    const vid = sqlValue("SELECT id FROM vehicle WHERE company_id=1 AND license_plate='CRIT-021'");
    const del = await deleteFromDetail(op.page, `${FRONT}/vehicles/${vid}`);
    check('CRIT-02', 'operador_a (ahora crítico) borra un vehículo (SEC-06 ahora pasa)', del?.includes('Registro eliminado.')
      && sqlValue(`SELECT COUNT(*) FROM vehicle WHERE company_id=1 AND id=${vid}`) === '0', del);
    await op.context.close();

    await page.goto(PAGE);
    await page.getByRole('button', { name: 'Quitar a Oscar Operador' }).click();
    since = logLength() - 1;
    msg = await saveList(page);
    check('CRIT-02', 'quitar operador_a → toast de éxito y BD solo con 1', msg?.includes('actualizada') && crit() === '1', `${msg} / ${crit()}`);
    await context.close();
  },

  async 'CRIT-03'() {
    sql('DELETE FROM critical_process_user WHERE company_id=1');
    const { context, page } = await login(browser, 'operador_a', 'Oper123');
    await page.goto(PAGE);
    const empty = await page.getByText('No hay usuarios de proceso crítico').waitFor({ timeout: 10000 }).then(() => true, () => false);
    check('CRIT-03', 'la pantalla muestra "No hay usuarios de proceso crítico"', empty);
    await addCritical(page, 'Administradora', 'Ana Administradora');
    let msg = await saveList(page);
    check('CRIT-03', 'bootstrap: operador_a (no crítico) asigna a admin_a', msg?.includes('actualizada') && crit() === '1', `${msg} / ${crit()}`);
    await page.goto(PAGE);
    await addCritical(page, 'Oscar', 'Oscar Operador');
    msg = await saveList(page);
    check('CRIT-03', 'ya con críticos, operador_a no puede cambiar la lista (403)', msg?.includes(FORBIDDEN_MSG) && crit() === '1', `${msg} / ${crit()}`);
    await context.close();
  },

  async 'CRIT-04'() {
    const t = await apiToken('admin_a', 'Admin123');
    const r = await api('PUT', '/users/critical-process', { token: t, body: [] });
    check('CRIT-04', 'PUT [] → 400 con el mensaje', r.status === 400 && r.json?.message === 'At least one critical process user is required.', `${r.status} ${r.text}`);
    const { context, page } = await login(browser, 'admin_a', 'Admin123');
    await page.goto(PAGE);
    await page.getByRole('button', { name: 'Quitar a Ana Administradora' }).click();
    const warn = await page.getByText('Si guardas la lista vacía, nadie podrá modificar ni eliminar registros sensibles.').isVisible();
    const msg = await saveList(page);
    note('CRIT-04', `UI: aviso de lista vacía visible=${warn}; al guardar: "${msg}"`);
    check('CRIT-04', 'UI: guardar la lista vacía muestra error y no cambia nada', !msg?.includes('actualizada') && crit() === '1', `${msg} / ${crit()}`);
    await context.close();
  },

  async 'CRIT-05'() {
    const { context, page } = await login(browser, 'admin_a', 'Admin123');
    await page.goto(PAGE);
    await addCritical(page, 'Oscar', 'Oscar Operador');
    await page.getByRole('button', { name: 'Quitar a Ana Administradora' }).click();
    const msg = await saveList(page);
    check('CRIT-05', 'admin_a guarda la lista sin incluirse (permitido)', msg?.includes('actualizada') && crit() === '2', `${msg} / ${crit()}`);
    await createVehicleUI(page, 'CRIT-051');
    const vid = sqlValue("SELECT id FROM vehicle WHERE company_id=1 AND license_plate='CRIT-051'");
    const del = await deleteFromDetail(page, `${FRONT}/vehicles/${vid}`);
    check('CRIT-05', 'admin_a pierde de inmediato el doble candado (borrar → 403)', del?.includes(FORBIDDEN_MSG) && sqlValue(`SELECT COUNT(*) FROM vehicle WHERE company_id=1 AND id=${vid}`) === '1', del);
    await context.close();
    note('CRIT-05', '⚠️ CONFIRMADO: un crítico puede quitarse a sí mismo y pierde el doble candado al instante.');

    const op = await apiToken('operador_a', 'Oper123');
    const d = await api('DELETE', `/vehicles/${vid}`, { token: op });
    const back = await api('PUT', '/users/critical-process', { token: op, body: [{ id: 1 }] });
    check('CRIT-05', 'operador_a (crítico) borra el vehículo y devuelve la lista a admin_a', d.status === 204 && back.status === 204 && crit() === '1', `${d.status} ${back.status} ${crit()}`);

    // Riesgo: dejar la lista solo con usuarios inactivos.
    sql('UPDATE user SET is_active=0 WHERE company_id=1 AND id=3');
    const admin = await apiToken('admin_a', 'Admin123');
    const r = await api('PUT', '/users/critical-process', { token: admin, body: [{ id: 3 }] });
    const lectorLogin = await apiToken('lector_a', 'Lector123');
    note('CRIT-05', `lista solo con lector_a inactivo: PUT → ${r.status}, críticos=${crit()}, lector_a puede entrar=${!!lectorLogin}`);
    if (r.status === 204) note('CRIT-05', '⚠️ CONFIRMADO: se acepta una lista solo con usuarios inactivos; nadie operativo queda crítico y solo se recupera por SQL.');
    sql('UPDATE user SET is_active=1 WHERE company_id=1 AND id=3; DELETE FROM critical_process_user WHERE company_id=1; INSERT INTO critical_process_user VALUES (1,1);');
    check('CRIT-05', 'restaurado por SQL: críticos=1 y lector_a activo', crit() === '1' && sqlValue('SELECT is_active FROM user WHERE company_id=1 AND id=3') === '1');
  },

  async 'CRIT-06'() {
    sql(`DELETE FROM user WHERE company_id=2 AND id=9; DELETE FROM personal_data WHERE company_id=2 AND id=9;
      INSERT INTO personal_data VALUES (2,9,'200000009','Beto','Empresa B',NULL,NULL,NULL); INSERT INTO user VALUES (2,9,'lector_b','LectB123',1,1);`);
    const t = await apiToken('admin_a', 'Admin123');
    for (const [label, body] of [['usuario 9 (solo existe en Empresa B)', [{ id: 9 }]], ['inexistente 999 junto a admin_a', [{ id: 1 }, { id: 999 }]]]) {
      const r = await api('PUT', '/users/critical-process', { token: t, body });
      check('CRIT-06', `${label} → 500 y lista intacta`, r.status === 500 && crit() === '1', `${r.status} ${r.text} / ${crit()}`);
    }
    check('CRIT-06', 'Empresa B sin cambios en críticos', sql('SELECT user_id FROM critical_process_user WHERE company_id=2').map((r) => r[0]).join(',') === '1');
    sql('DELETE FROM user WHERE company_id=2 AND id=9; DELETE FROM personal_data WHERE company_id=2 AND id=9;');
  },

  async 'CRIT-07'() {
    const t = await apiToken('admin_a', 'Admin123');
    const r = await api('PUT', '/users/critical-process', { token: t, body: [{ id: 1 }] });
    note('CRIT-07', `API: guardar la misma lista → ${r.status}; críticos=${crit()}`);
    if (r.status === 404) note('CRIT-07', '⚠️ CONFIRMADO: la API responde 404 cuando la lista no cambia.');
    else note('CRIT-07', '⚠️ NO REPRODUCIDO: la API responde 204. Con UseAffectedRows=false el INSERT ... ON DUPLICATE KEY UPDATE cuenta la fila encontrada, así que el procedimiento devuelve 1.');
    check('CRIT-07', 'la lista no cambió', crit() === '1', crit());
    const { context, page } = await login(browser, 'admin_a', 'Admin123');
    await page.goto(PAGE);
    await page.getByRole('button', { name: 'Quitar a Ana Administradora' }).click();
    await addCritical(page, 'Administradora', 'Ana Administradora');
    const disabled = await page.getByRole('button', { name: 'Guardar lista' }).isDisabled();
    note('CRIT-07', `UI: tras quitar y volver a agregar al mismo usuario, "Guardar lista" deshabilitado=${disabled}. La acción saveCriticalProcessUsers además trata el 404 como éxito (features/users/actions.ts).`);
    check('CRIT-07', 'UI no permite enviar una lista sin cambios', disabled);
    await context.close();
  },

  async 'CRIT-08'() {
    const t = await apiToken('admin_a', 'Admin123');
    sql('UPDATE user SET is_active=0 WHERE company_id=1 AND id=1');
    const c = await api('POST', '/vehicles', { token: t, body: vehicleBody('CRIT-081') });
    const vid = sqlValue("SELECT id FROM vehicle WHERE company_id=1 AND license_plate='CRIT-081'");
    const since = logLength() - 1;
    const d = await api('DELETE', `/vehicles/${vid}`, { token: t });
    const relogin = await apiToken('admin_a', 'Admin123');
    sql('UPDATE user SET is_active=1 WHERE company_id=1 AND id=1');
    note('CRIT-08', `admin_a inactivo con token vigente: POST /vehicles → ${c.status}, DELETE /vehicles/${vid} → ${d.status}; nuevo login posible=${!!relogin}`);
    await sleep(500);
    if (d.status === 204) note('CRIT-08', '⚠️ CONFIRMADO: un crítico desactivado sigue ejecutando acciones críticas mientras viva su token (no se revisa is_active).');
    check('CRIT-08', 'log de la acción crítica', logLines(`Critical process: deleting Vehicle ${vid} by user 1`, since).length === 1);
    check('CRIT-08', 'admin_a reactivado y sin vehículos de prueba', sqlValue('SELECT is_active FROM user WHERE company_id=1 AND id=1') === '1'
      && sqlValue("SELECT COUNT(*) FROM vehicle WHERE company_id=1 AND license_plate LIKE 'CRIT-%'") === '0');
  },
};

const start = process.argv[2] ?? 'CRIT-01';
let run = false;
try {
  for (const [id, fn] of Object.entries(cases)) {
    if (id === start) run = true;
    if (!run) continue;
    console.log(`== ${id}`);
    await fn();
  }
} finally {
  await browser.close();
}
console.log('FIN CRIT');
