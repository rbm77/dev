// Fase 2 — SEC-01..18. Uso: node fase2-sec.mjs [SEC-xx inicial]
import fs from 'node:fs';
import { newBrowser, login, check, note, sql, sqlValue, api, apiToken, logLength, logLines, sleep, FRONT } from './lib.mjs';
import { createVehicleUI, deleteFromDetail, anyToast } from './ui.mjs';

const FORBIDDEN_MSG = 'Algunas operaciones requieren un usuario de proceso crítico';
const ALL_NAV = [
  '/payment-requests', '/payments', '/debtors', '/payment-periods', '/exemptions/specific', '/exemptions/periodic', '/vacations',
  '/students', '/routes', '/grades', '/vehicles', '/maintenances', '/incidents', '/custom-transports', '/employees',
  '/expenses/general', '/settings/company', '/settings/users', '/settings/roles', '/settings/critical-users', '/settings/integrations',
];
const CONFIG = 'c:\\Workspace\\dev\\Backend\\Buslogix\\Buslogix\\appsettings.Development.json';
const KEYS = {
  EmailRetrievalService: 'test-key-email',
  MessageExtractionPurgeService: 'test-key-purge',
  MessageExtractionRetryService: 'test-key-retry',
  PaymentAutoApprovalService: 'test-key-auto-approval',
  PaymentMatchingService: 'test-key-matching',
  PaymentPeriodSchedulingService: 'test-key-scheduling',
  SmsIngestionService: 'test-key-sms',
};
// Endpoint de servicio -> [servicio dueño, cuerpo]
const SERVICE_ENDPOINTS = [
  ['/email-ingestion/poll', 'EmailRetrievalService'],
  ['/message-extraction/purge-history', 'MessageExtractionPurgeService'],
  ['/message-extraction/retry-failures', 'MessageExtractionRetryService'],
  ['/payment-requests/auto-approve', 'PaymentAutoApprovalService'],
  ['/payment-requests/match-pending', 'PaymentMatchingService'],
  ['/payment-periods/schedule', 'PaymentPeriodSchedulingService'],
  ['/sms-ingestion/receive', 'SmsIngestionService'],
];

const browser = await newBrowser();
const dbChecksum = () => sql('CHECKSUM TABLE ' + sql('SHOW TABLES').map((r) => r[0]).join(', ')).map((r) => r.join('=')).join(';');
const navHrefs = async (page) =>
  (await page.locator('nav[aria-label="Navegación principal"]').first().locator('a').evaluateAll((as) => as.map((a) => a.getAttribute('href'))))
    .filter((h) => h !== '/');
const WRITE_RX = /^(Nuev|Registrar|Guardar|Eliminar|Editar|Agregar|Crear|Quitar)/i;
async function writeControls(page) {
  const names = [];
  for (const role of ['button', 'link', 'combobox']) {
    for (const el of await page.getByRole(role).all()) {
      if (!(await el.isVisible())) continue;
      const n = ((await el.getAttribute('aria-label')) || (await el.innerText()) || '').trim();
      if (WRITE_RX.test(n)) names.push(n);
    }
  }
  return names;
}
const serviceCall = (path, key, extraHeaders = {}) =>
  api('POST', path, {
    headers: key === undefined ? extraHeaders : { 'X-Api-Key': key, ...extraHeaders },
    body: path === '/sms-ingestion/receive' ? { companyId: 1, messageText: 'sin texto bancario' } : undefined,
  });

const cases = {
  async 'SEC-00'() {
    // Datos de apoyo (SQL): rol con solo VEHICLE escritura y rol con solo STUDENT lectura.
    sql(`DELETE FROM user WHERE company_id=1 AND id IN (7,8); DELETE FROM personal_data WHERE company_id=1 AND id IN (7,8);
      DELETE FROM permission WHERE company_id=1 AND role_id IN (5,6); DELETE FROM role WHERE company_id=1 AND id IN (5,6);
      INSERT INTO role VALUES (1,5,'SoloVehiculo'),(1,6,'SoloEstudiante');
      INSERT INTO permission VALUES (1,5,7,1),(1,6,10,0);
      INSERT INTO personal_data VALUES (1,7,'500000007','Vera','Vehiculo',NULL,NULL,NULL),(1,8,'500000008','Esteban','Estudiante',NULL,NULL,NULL);
      INSERT INTO user VALUES (1,7,'veh_a','Veh123',5,1),(1,8,'est_a','Est123',6,1);`);
    check('SEC-00', 'usuarios veh_a y est_a creados', sqlValue("SELECT COUNT(*) FROM user WHERE username IN ('veh_a','est_a')") === '2');
  },

  async 'SEC-01'() {
    const expected = { admin_a: ALL_NAV, lector_a: ALL_NAV, est_a: ['/students'] };
    const pages = ['/vehicles', '/vehicles/1', '/students', '/students/1', '/routes', '/grades', '/employees', '/employees/5',
      '/settings/company', '/settings/users', '/settings/roles', '/settings/critical-users'];
    const totals = {};
    for (const [u, p] of [['admin_a', 'Admin123'], ['lector_a', 'Lector123'], ['est_a', 'Est123']]) {
      const { context, page } = await login(browser, u, p);
      const hrefs = await navHrefs(page);
      const exp = expected[u];
      check('SEC-01', `menú de ${u} (${hrefs.length} ítems)`, hrefs.length === exp.length && exp.every((h) => hrefs.includes(h)), hrefs.join(' '));
      if (u !== 'est_a') {
        totals[u] = 0;
        const perPage = [];
        for (const path of pages) {
          await page.goto(`${FRONT}${path}`);
          await page.waitForLoadState('networkidle');
          const w = await writeControls(page);
          totals[u] += w.length;
          perPage.push(`${path}:${w.length}`);
          if (u === 'lector_a') check('SEC-01', `lector_a sin acciones de escritura en ${path}`, w.length === 0, w.join(', '));
        }
        console.log(`   ${u} controles de escritura → ${perPage.join(' ')}`);
      }
      await context.close();
    }
    check('SEC-01', 'admin_a sí ve acciones de escritura (control de la prueba)', totals.admin_a > 10, `total ${totals.admin_a}`);
  },

  async 'SEC-02'() {
    const t = await apiToken('lector_a', 'Lector123');
    const before = sqlValue('SELECT COUNT(*) FROM vehicle');
    const r = await api('POST', '/vehicles', { token: t, body: { licensePlate: 'SEC-021', make: 'Kia', model: 'K', manufactureYear: 2020, capacity: 10, mileage: 1, acquisitionDate: '2022-01-01', isActive: true } });
    check('SEC-02', 'POST /vehicles con lector_a → 403', r.status === 403, `status ${r.status}`);
    check('SEC-02', 'sin fila nueva', sqlValue('SELECT COUNT(*) FROM vehicle') === before);
  },

  async 'SEC-03'() {
    const { context, page } = await login(browser, 'est_a', 'Est123');
    for (const path of ['/payments', '/payments/new']) {
      await page.goto(`${FRONT}${path}`);
      const na = await page.getByText('No tienes acceso a esta sección').isVisible();
      const rows = await page.locator('table tbody tr').count();
      check('SEC-03', `${path} muestra "sin acceso" y ningún dato`, na && rows === 0, `noAccess=${na}, filas=${rows}`);
    }
    await context.close();
  },

  async 'SEC-04'() {
    const t = await apiToken('veh_a', 'Veh123');
    const r = await api('GET', '/vehicles', { token: t });
    check('SEC-04', 'veh_a (solo VEHICLE.WRITE) GET /vehicles → 200', r.status === 200 && r.json?.items?.length >= 2, `status ${r.status}, items ${r.json?.items?.length}`);
    const s = await api('GET', '/students', { token: t });
    check('SEC-04', 'control: GET /students → 403', s.status === 403, `status ${s.status}`);
  },

  async 'SEC-05'() {
    const { context, page } = await login(browser, 'operador_a', 'Oper123');
    sql('DELETE FROM permission WHERE company_id=1 AND role_id=2 AND resource_id=7');
    const msg1 = await createVehicleUI(page, 'SEC-051');
    const v1 = sqlValue("SELECT id FROM vehicle WHERE company_id=1 AND license_plate='SEC-051'");
    sql('UPDATE user SET is_active=0 WHERE company_id=1 AND id=2');
    const msg2 = await createVehicleUI(page, 'SEC-052');
    const v2 = sqlValue("SELECT id FROM vehicle WHERE company_id=1 AND license_plate='SEC-052'");
    sql('INSERT INTO permission VALUES (1,2,7,1); UPDATE user SET is_active=1 WHERE company_id=1 AND id=2');
    note('SEC-05', `sin permiso VEHICLE en el rol: toast "${msg1}", vehículo id ${v1}`);
    note('SEC-05', `con operador_a inactivo: toast "${msg2}", vehículo id ${v2}`);
    if (v1 && v2) note('SEC-05', '⚠️ CONFIRMADO: el JWT conserva permisos y sigue sirviendo con el usuario inactivo hasta que expire.');
    else note('SEC-05', 'defecto NO reproducido');
    check('SEC-05', 'permiso y estado de operador_a restaurados', sqlValue('SELECT COUNT(*) FROM permission WHERE company_id=1 AND role_id=2') === '26' && sqlValue('SELECT is_active FROM user WHERE company_id=1 AND id=2') === '1');
    await context.close();
  },

  async 'SEC-06'() {
    const id = sqlValue("SELECT id FROM vehicle WHERE company_id=1 AND license_plate='SEC-051'");
    const { context, page } = await login(browser, 'operador_a', 'Oper123');
    const msg = await deleteFromDetail(page, `${FRONT}/vehicles/${id}`);
    check('SEC-06', 'toast de proceso crítico', msg?.includes(FORBIDDEN_MSG), msg);
    check('SEC-06', 'vehículo intacto', sqlValue(`SELECT COUNT(*) FROM vehicle WHERE company_id=1 AND id=${id}`) === '1');
    await context.close();
  },

  async 'SEC-07'() {
    const ids = sql("SELECT id FROM vehicle WHERE company_id=1 AND license_plate IN ('SEC-051','SEC-052') ORDER BY id").map((r) => r[0]);
    const { context, page } = await login(browser, 'admin_a', 'Admin123');
    for (const id of ids) {
      const since = logLength() - 1;
      const msg = await deleteFromDetail(page, `${FRONT}/vehicles/${id}`);
      await page.waitForURL(`${FRONT}/vehicles`);
      check('SEC-07', `vehículo ${id}: toast "Registro eliminado." y vuelve a /vehicles`, msg?.includes('Registro eliminado.'), msg);
      check('SEC-07', `vehículo ${id}: fila eliminada`, sqlValue(`SELECT COUNT(*) FROM vehicle WHERE company_id=1 AND id=${id}`) === '0');
      await sleep(500);
      const lines = logLines(`Critical process: deleting Vehicle ${id} by user 1 (company 1).`, since);
      check('SEC-07', `vehículo ${id}: log Warning`, lines.length === 1 && lines[0].includes('[WRN]') && lines[0].includes('[1]'), lines[0]);
    }
    await context.close();
  },

  async 'SEC-08'() {
    const t = await apiToken('operador_a', 'Oper123');
    const calls = [
      ['DELETE', '/users/3'], ['DELETE', '/roles/3'], ['DELETE', '/employees/5'], ['DELETE', '/employees/5/salaries/1'],
      ['DELETE', '/students/1'], ['DELETE', '/students/1/contacts/1'], ['DELETE', '/vehicles/1'], ['DELETE', '/routes/1'],
      ['DELETE', '/grades/1'], ['DELETE', '/maintenances/1'], ['DELETE', '/incidents/1'], ['DELETE', '/custom-transports/1'],
      ['DELETE', '/expenses/1'], ['DELETE', '/payments/1'], ['DELETE', '/vacation/1'], ['DELETE', '/periodic-exemptions/1'],
      ['DELETE', '/specific-exemptions/1'], ['DELETE', '/payment-period-requests/1'], ['DELETE', '/email-accounts/1'],
      ['DELETE', '/email-senders/1'], ['DELETE', '/whatsapp-accounts/1'],
      ['PUT', '/users/3', {}], ['PUT', '/roles/3/permissions', [{ resourceId: 1, isEditable: true }]], ['PUT', '/payments/1', {}],
      ['PUT', '/expenses/1', {}], ['PUT', '/fuel-expenses/1', {}], ['PUT', '/maintenance-expenses/1', {}],
      ['PUT', '/salary-expenses/1', {}], ['PUT', '/incident-expenses/1', {}], ['PUT', '/vacation/1', {}],
      ['PUT', '/periodic-exemptions/1', {}], ['PUT', '/specific-exemptions/1', {}], ['PUT', '/payment-period-requests/1', {}],
      ['PUT', '/custom-transports/1', {}], ['PUT', '/users/critical-process', [{ id: 2 }]],
    ];
    const before = dbChecksum();
    const since = logLength() - 1;
    const bad = [];
    for (const [m, p, body] of calls) {
      const r = await api(m, p, { token: t, body });
      if (r.status !== 403) bad.push(`${m} ${p} → ${r.status}`);
    }
    check('SEC-08', `${calls.length} acciones protegidas → 403`, bad.length === 0, bad.join('; '));
    check('SEC-08', 'BD sin cambios (CHECKSUM de todas las tablas)', dbChecksum() === before);
    check('SEC-08', 'sin líneas "Critical process" del usuario 2', logLines('by user 2 ', since).length === 0);
  },

  async 'SEC-09'() {
    const admin = await apiToken('admin_a', 'Admin123');
    const op = await apiToken('operador_a', 'Oper123');
    const post = async (p, body) => {
      const r = await api('POST', p, { token: admin, body });
      check('SEC-09', `preparación: POST ${p} (admin_a)`, r.status === 201, `status ${r.status} ${r.text}`);
    };
    await post('/students/1/contacts', { phoneNumber: '88887777', description: 'Mamá SEC09', isActive: true });
    await post('/maintenances', { vehicleId: 1, description: 'Aceite SEC09', type: 1, scheduledDate: '2027-01-15' });
    await post('/incidents', { vehicleId: 1, driverId: 5, date: '2026-12-01', description: 'Retraso SEC09', type: 3, correctiveActions: 'Ninguna' });
    await post('/email-accounts', { emailAddress: 'sec09@test.local', appPassword: 'x', imapHost: 'imap.invalid', imapPort: 993, isActive: false });
    await post('/whatsapp-accounts', { phoneNumberId: '000SEC09', accessToken: 'fake', isActive: false });
    await post('/custom-transports', { scheduledDate: '2027-01-20', vehicleId: 1, driverId: 5, amount: 50000, description: 'Paseo SEC09' });
    const get = async (p) => (await api('GET', p, { token: admin })).json;
    const find = (list, pred) => (list.items ?? list).find(pred);
    // Las listas no traen la descripción: el id se toma de la BD y el registro completo del detalle.
    const contact = find(await get('/students/1/contacts'), (x) => x.description === 'Mamá SEC09');
    const mant = await get(`/maintenances/${sqlValue("SELECT id FROM maintenance WHERE company_id=1 AND description='Aceite SEC09'")}`);
    const inc = await get(`/incidents/${sqlValue("SELECT id FROM incident WHERE company_id=1 AND description='Retraso SEC09'")}`);
    const mail = find(await get('/email-accounts'), (x) => x.emailAddress === 'sec09@test.local');
    const wa = find(await get('/whatsapp-accounts'), (x) => x.phoneNumberId === '000SEC09');
    const ct = await get(`/custom-transports/${sqlValue("SELECT id FROM custom_transport WHERE company_id=1 AND description='Paseo SEC09'")}`);
    console.log('   detalle mantenimiento:', JSON.stringify(mant), '| transporte:', JSON.stringify(ct));
    check('SEC-09', 'preparación: ids obtenidos', contact && mant && inc && mail && wa && ct,
      `contacto ${contact?.id}, mant ${mant?.id}, inc ${inc?.id}, correo ${mail?.id}, wa ${wa?.id}, transporte ${ct?.id}`);

    const originals = {};
    for (const p of ['/students/1', '/vehicles/1', '/routes/1', '/grades/1', '/employees/6', '/roles/3']) originals[p] = await get(p);
    const updates = [
      ['/students/1', { ...originals['/students/1'], address: 'San José SEC09' }, `SELECT address FROM student WHERE company_id=1 AND id=1`, 'San José SEC09'],
      ['/vehicles/1', { ...originals['/vehicles/1'], mileage: 50001 }, `SELECT mileage FROM vehicle WHERE company_id=1 AND id=1`, '50001'],
      ['/routes/1', { ...originals['/routes/1'], description: 'Recorrido norte SEC09' }, `SELECT description FROM route WHERE company_id=1 AND id=1`, 'Recorrido norte SEC09'],
      ['/grades/1', { description: 'Primer grado SEC09' }, `SELECT description FROM grade WHERE company_id=1 AND id=1`, 'Primer grado SEC09'],
      ['/employees/6', { ...originals['/employees/6'], address: 'Heredia SEC09' }, `SELECT address FROM personal_data WHERE company_id=1 AND id=6`, 'Heredia SEC09'],
      ['/roles/3', { description: 'Lector SEC09' }, `SELECT description FROM role WHERE company_id=1 AND id=3`, 'Lector SEC09'],
      [`/students/1/contacts/${contact.id}`, { ...contact, description: 'Papá SEC09' }, `SELECT description FROM contact WHERE company_id=1 AND id=${contact.id}`, 'Papá SEC09'],
      [`/maintenances/${mant.id}`, { ...mant, description: 'Aceite SEC09 editado' }, null, null],
      [`/incidents/${inc.id}`, { ...inc, correctiveActions: 'Capacitación SEC09' }, `SELECT corrective_actions FROM incident WHERE company_id=1 AND id=${inc.id}`, 'Capacitación SEC09'],
      [`/email-accounts/${mail.id}`, { ...mail, appPassword: 'x', imapPort: 994 }, `SELECT imap_port FROM email_account WHERE company_id=1 AND id=${mail.id}`, '994'],
      [`/whatsapp-accounts/${wa.id}`, { ...wa, accessToken: 'fake', phoneNumberId: '000SEC09B' }, `SELECT phone_number_id FROM whatsapp_account WHERE company_id=1 AND id=${wa.id}`, '000SEC09B'],
      [`/maintenances/${mant.id}/complete`, { ...mant, completedDate: '2026-12-20' }, null, null],
      [`/custom-transports/${ct.id}/complete`, { ...ct, completedDate: '2026-12-20' }, null, null],
    ];
    for (const [p, body, q, exp] of updates) {
      const r = await api('PUT', p, { token: op, body });
      const val = q ? sqlValue(q) : null;
      check('SEC-09', `operador_a PUT ${p} → 204${q ? ' y BD actualizada' : ''}`, r.status === 204 && (!q || val === exp), `status ${r.status} ${r.text} bd=${val}`);
    }
    const mDone = { id: sqlValue("SELECT id FROM maintenance WHERE company_id=1 AND description='Aceite SEC09 editado' AND completed_date IS NOT NULL") };
    const ctDone = { id: sqlValue("SELECT id FROM custom_transport WHERE company_id=1 AND description='Paseo SEC09' AND completed_date IS NOT NULL") };
    console.log('   BD:', sql('SELECT * FROM maintenance').map((r) => r.join('|')).join(' ; '), '/', sql('SELECT * FROM scheduled_maintenance').map((r) => r.join('|')).join(' ; '),
      '/', sql('SELECT * FROM custom_transport').map((r) => r.join('|')).join(' ; '), '/', sql('SELECT * FROM scheduled_custom_transport').map((r) => r.join('|')).join(' ; '));
    check('SEC-09', 'mantenimiento editado y completado (BD)', !!mDone.id, JSON.stringify(mDone));
    check('SEC-09', 'transporte especial completado (BD)', !!ctDone.id, JSON.stringify(ctDone));

    // Restaurar y limpiar (admin_a)
    for (const [p, body] of Object.entries(originals)) {
      const r = await api('PUT', p, { token: admin, body });
      check('SEC-09', `restaurar ${p}`, r.status === 204, `status ${r.status}`);
    }
    for (const p of [`/students/1/contacts/${contact.id}`, `/incidents/${inc.id}`, `/maintenances/${mDone.id}`, `/custom-transports/${ctDone.id}`,
      `/email-accounts/${mail.id}`, `/whatsapp-accounts/${wa.id}`]) {
      const r = await api('DELETE', p, { token: admin });
      check('SEC-09', `limpieza DELETE ${p}`, r.status === 204, `status ${r.status} ${r.text}`);
    }
    const left = sql(`SELECT (SELECT COUNT(*) FROM contact)+(SELECT COUNT(*) FROM incident)+(SELECT COUNT(*) FROM maintenance)+(SELECT COUNT(*) FROM scheduled_maintenance)
      +(SELECT COUNT(*) FROM custom_transport)+(SELECT COUNT(*) FROM scheduled_custom_transport)+(SELECT COUNT(*) FROM email_account)+(SELECT COUNT(*) FROM whatsapp_account)`)[0][0];
    check('SEC-09', 'tablas de apoyo vacías tras la limpieza', left === '0', `filas restantes ${left}`);
  },

  async 'SEC-10'() {
    sql(`INSERT INTO payment VALUES (1,1,'2026-12-01',100.00,1); CALL insert_payment_request(1,'2026-12-01',100.00,1,'SEC10-REF');`);
    const prId = sqlValue("SELECT id FROM payment_request WHERE company_id=1 AND receipt_reference='SEC10-REF'");
    const a = await apiToken('admin_a', 'Admin123');
    const b = await apiToken('admin_b', 'AdminB123');
    for (const p of ['/students/1', '/vehicles/1', '/payments/1', `/payment-requests/${prId}`]) {
      const ra = await api('GET', p, { token: a });
      const rb = await api('GET', p, { token: b });
      check('SEC-10', `GET ${p}: admin_a 200 / admin_b 404`, ra.status === 200 && rb.status === 404, `A ${ra.status}, B ${rb.status} ${rb.text}`);
    }
    sql(`DELETE FROM payment WHERE company_id=1 AND id=1; DELETE FROM payment_request WHERE company_id=1 AND id=${prId};`);
  },

  async 'SEC-11'() {
    const b = await apiToken('admin_b', 'AdminB123');
    const a = await apiToken('admin_a', 'Admin123');
    for (const [p, body] of [
      ['/routes', { name: 'Ruta B', description: 'Recorrido B', isActive: true }],
      ['/grades', { description: 'Grado B' }],
      ['/vehicles', { licensePlate: 'ZZZ-999', make: 'Mercedes', model: 'Sprinter', manufactureYear: 2021, capacity: 18, mileage: 100, acquisitionDate: '2023-01-01', isActive: true }],
    ]) {
      const r = await api('POST', p, { token: b, body });
      check('SEC-11', `admin_b POST ${p}`, r.status === 201, `status ${r.status}`);
    }
    const routeB = sqlValue("SELECT id FROM route WHERE company_id=2 AND name='Ruta B'");
    const gradeB = sqlValue("SELECT id FROM grade WHERE company_id=2 AND description='Grado B'");
    const r = await api('POST', '/students', { token: b, body: { name: 'Zacarías', lastName: 'Bravo Beta', address: 'Cartago', identityDocument: '900000001', routeId: +routeB, gradeId: +gradeB, isActive: true } });
    check('SEC-11', 'admin_b crea estudiante en B', r.status === 201, `status ${r.status}`);
    console.log('   estudiantes con id 1:', sql('SELECT company_id,id,name,last_name FROM student WHERE id=1').map((x) => x.join('|')).join(' ; '));
    check('SEC-11', 'existe id 1 en A y en B', sqlValue('SELECT COUNT(*) FROM student WHERE id=1') === '2');
    const g = await api('GET', '/students/1', { token: b });
    check('SEC-11', 'admin_b GET /students/1 devuelve el de B', g.json?.name === 'Zacarías', g.text);
    const u = await api('PUT', '/students/1', { token: b, body: { ...g.json, name: 'Zacarías Editado' } });
    check('SEC-11', 'admin_b PUT /students/1 → 204', u.status === 204, `status ${u.status}`);
    check('SEC-11', 'BD: B cambió, A intacto', sqlValue('SELECT name FROM student WHERE company_id=2 AND id=1') === 'Zacarías Editado'
      && sqlValue('SELECT name FROM student WHERE company_id=1 AND id=1') === 'Luis');
    const ga = await api('GET', '/students/1', { token: a });
    check('SEC-11', 'admin_a sigue viendo a Luis', ga.json?.name === 'Luis', ga.json?.name);
  },

  async 'SEC-12'() {
    const a = await apiToken('admin_a', 'Admin123');
    const before = sql('SELECT * FROM company WHERE id=2')[0].join('|');
    const g = await api('GET', '/companies/2', { token: a });
    const p = await api('PUT', '/companies/2', { token: a, body: { name: 'Hackeada', phoneNumber: '1', email: 'x@x.com', autoApprovalEnabled: true } });
    check('SEC-12', 'GET /companies/2 → 403', g.status === 403, `status ${g.status}`);
    check('SEC-12', 'PUT /companies/2 → 403', p.status === 403, `status ${p.status}`);
    check('SEC-12', 'Empresa B intacta', sql('SELECT * FROM company WHERE id=2')[0].join('|') === before);
  },

  async 'SEC-13'() {
    const { context, page } = await login(browser, 'admin_a', 'Admin123');
    const forbidden = { '/students': ['Zacarías', 'Bravo'], '/routes': ['Ruta B'], '/grades': ['Grado B'], '/vehicles': ['ZZZ-999'],
      '/settings/users': ['admin_b', 'Bruno'], '/employees': ['Bruno'] };
    for (const [path, words] of Object.entries(forbidden)) {
      await page.goto(`${FRONT}${path}`);
      await page.waitForLoadState('networkidle');
      const text = await page.locator('main').innerText();
      const leaked = words.filter((w) => text.includes(w));
      check('SEC-13', `${path} no muestra datos de B`, leaked.length === 0, leaked.join(','));
    }
    const look = async (ep, q) => (await (await page.request.get(`${FRONT}/api/lookups/${ep}?q=${encodeURIComponent(q)}`)).json()).items;
    for (const [ep, q] of [['students', 'Zacarías'], ['students', 'Bravo'], ['students', '900000001'], ['users', 'Bruno'], ['users', '200000001']]) {
      const items = await look(ep, q);
      check('SEC-13', `lookup ${ep}?q=${q} vacío`, items.length === 0, JSON.stringify(items));
    }
    const ctl = await look('students', 'Luis');
    check('SEC-13', 'control: lookup students?q=Luis encuentra al de A', ctl.length === 1, JSON.stringify(ctl));
    const ctl2 = await look('users', 'Oscar');
    check('SEC-13', 'control: lookup users?q=Oscar encuentra a operador_a', ctl2.length === 1, JSON.stringify(ctl2));
    await context.close();
  },

  async 'SEC-14'() {
    const a = await apiToken('admin_a', 'Admin123');
    const r1 = await api('POST', '/payment-periods/schedule');
    const r2 = await api('POST', '/payment-periods/schedule', { token: a });
    check('SEC-14', 'sin encabezado → 401', r1.status === 401, `status ${r1.status}`);
    check('SEC-14', 'con JWT de admin_a → 401', r2.status === 401, `status ${r2.status}`);
  },

  async 'SEC-15'() {
    const since = logLength() - 1;
    const r = await serviceCall('/payment-periods/schedule', 'invalida');
    await sleep(500);
    const lines = logLines('Invalid API key presented.', since);
    check('SEC-15', 'X-Api-Key inválida → 401', r.status === 401, `status ${r.status}`);
    check('SEC-15', 'log Warning "Invalid API key presented."', lines.length >= 1 && lines[0].includes('[WRN]'), lines[0]);
  },

  async 'SEC-16'() {
    check('SEC-16', 'no hay cuentas de correo activas (poll no sale a IMAP)', sqlValue('SELECT COUNT(*) FROM email_account WHERE is_active=1') === '0');
    const bad = [];
    const own = [];
    for (const [path, owner] of SERVICE_ENDPOINTS) {
      for (const [svc, key] of Object.entries(KEYS)) {
        let r;
        if (svc === owner && path === '/sms-ingestion/receive') {
          // Con su propia clave se manda texto vacío: autentica y responde 400 sin encolar nada (no llega a la IA).
          r = await api('POST', path, { headers: { 'X-Api-Key': key }, body: { companyId: 1, messageText: '' } });
          if (r.status !== 400) bad.push(`${path} con ${svc} → ${r.status} (esperado 400)`);
        } else {
          r = await serviceCall(path, key);
          const exp = svc === owner ? 202 : 403;
          if (r.status !== exp) bad.push(`${path} con ${svc} → ${r.status} (esperado ${exp})`);
        }
        if (svc === owner) own.push(`${path}=${r.status}`);
      }
    }
    console.log('   con su propia clave:', own.join(' '));
    check('SEC-16', 'matriz 7×7: cada endpoint solo acepta su clave (42 → 403)', bad.length === 0, bad.join('; '));
    await sleep(2000);
  },

  async 'SEC-17'() {
    const r = await api('GET', '/students', { headers: { 'X-Api-Key': KEYS.SmsIngestionService } });
    check('SEC-17', 'GET /students con clave de servicio → 401', r.status === 401, `status ${r.status}`);
  },

  async 'SEC-18'() {
    const original = fs.readFileSync(CONFIG, 'utf8');
    const write = async (mutate) => {
      const cfg = JSON.parse(original);
      mutate(cfg.ServiceApiKeys);
      fs.writeFileSync(CONFIG, JSON.stringify(cfg, null, 2));
      await sleep(2500);
    };
    try {
      await write((k) => { k.SmsIngestionService = ''; });
      const r1 = await serviceCall('/sms-ingestion/receive', 'test-key-sms');
      const r2 = await serviceCall('/sms-ingestion/receive', '');
      check('SEC-18', 'clave vacía: la clave anterior ya no autentica → 401', r1.status === 401, `status ${r1.status}`);
      check('SEC-18', 'clave vacía: encabezado vacío → 401', r2.status === 401, `status ${r2.status}`);
      // Duplicada: Sms (antes en el archivo) y Email (antes alfabéticamente) comparten clave.
      await write((k) => { k.SmsIngestionService = 'dup-key'; k.EmailRetrievalService = 'dup-key'; });
      // Primero poll (0 cuentas activas, sin efecto). Solo se llama a SMS si poll ganó, porque entonces SMS recibe 403
      // antes de encolar; si ganara SMS, mandarle texto podría llegar a la IA.
      const poll = await serviceCall('/email-ingestion/poll', 'dup-key');
      let sms = { status: 'no llamado' };
      if (poll.status === 202) sms = await serviceCall('/sms-ingestion/receive', 'dup-key');
      note('SEC-18', `clave duplicada Sms/Email: /email-ingestion/poll → ${poll.status}, /sms-ingestion/receive → ${sms.status}`);
      const winner = poll.status === 202 ? 'EmailRetrievalService (primero en orden alfabético; en el archivo va después de Sms)' : 'SmsIngestionService (primero en el archivo)';
      note('SEC-18', `⚠️ CONFIRMADO: gana ${winner}; el otro servicio recibe 403. No hay validación de claves vacías o repetidas al arrancar.`);
      check('SEC-18', 'uno de los dos servicios queda bloqueado (403)', poll.status === 403 || sms.status === 403, `poll ${poll.status}, sms ${sms.status}`);
    } finally {
      fs.writeFileSync(CONFIG, original);
      await sleep(2500);
    }
    const r = await serviceCall('/payment-periods/schedule', 'test-key-scheduling');
    check('SEC-18', 'configuración restaurada (clave de scheduling vuelve a funcionar)', r.status === 202 && fs.readFileSync(CONFIG, 'utf8') === original, `status ${r.status}`);
    const s = await serviceCall('/sms-ingestion/receive', 'test-key-email');
    check('SEC-18', 'configuración restaurada (clave de email vuelve a dar 403 en SMS)', s.status === 403, `status ${s.status}`);
  },
};

const start = process.argv[2] ?? 'SEC-00';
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
console.log('FIN SEC');
