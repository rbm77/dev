// Fase 2 — COMP-01..04 (COMP-04 solo incisos a, b, c, e). Uso: node fase2-comp.mjs [COMP-xx inicial]
import { newBrowser, login, check, note, sql, sqlValue, api, apiToken, logLength, logLines, sleep, FRONT } from './lib.mjs';
import { field, toast, countActions } from './ui.mjs';

const browser = await newBrowser();
const company = () => sql('SELECT name, IFNULL(phone_number,"NULL"), IFNULL(email,"NULL"), is_active, auto_approval_enabled FROM company WHERE id=1')[0];
const ORIGINAL = ['Empresa A', '22223333', 'empresa.a@test.local', '1', '0'];

async function forceValue(locator, value) {
  await locator.evaluate((el, v) => {
    Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value').set.call(el, v);
    el.dispatchEvent(new Event('input', { bubbles: true }));
  }, value);
}
const fieldErrors = async (page) => (await page.locator('[data-slot="field-error"]').allInnerTexts()).map((t) => t.trim());

async function trigger(path, key, summary) {
  const since = logLength() - 1;
  const r = await api('POST', path, { headers: { 'X-Api-Key': key } });
  check('COMP-04', `POST ${path} → 202`, r.status === 202, `status ${r.status}`);
  for (let i = 0; i < 30; i++) {
    const l = logLines(summary, since);
    if (l.length) return l[l.length - 1].replace(/^.*\] /, '');
    await sleep(500);
  }
  check('COMP-04', `resumen "${summary}" en el log`, false, 'no apareció');
}

async function saveCompanyUI(page, [name, phone, email], auto) {
  await page.goto(`${FRONT}/settings/company`);
  await field(page, 'Nombre').fill(name);
  await field(page, 'Teléfono').fill(phone);
  await field(page, 'Correo electrónico').fill(email);
  const sw = page.getByRole('switch', { name: 'Aprobación automática de pagos' });
  if ((await sw.getAttribute('aria-checked') === 'true') !== auto) await sw.click();
  await page.getByRole('button', { name: 'Guardar cambios' }).click();
  return toast(page, 'Datos de la empresa actualizados.');
}

const cases = {
  async 'COMP-01'() {
    check('COMP-01', 'estado inicial de Empresa A', company().join('|') === ORIGINAL.join('|'), company().join('|'));
    const { context, page } = await login(browser, 'admin_a', 'Admin123');
    await page.goto(`${FRONT}/settings/company`);
    check('COMP-01', 'la pantalla muestra los datos actuales', await field(page, 'Nombre').inputValue() === 'Empresa A'
      && await field(page, 'Teléfono').inputValue() === '22223333' && await field(page, 'Correo electrónico').inputValue() === 'empresa.a@test.local');
    await saveCompanyUI(page, ['Empresa A Editada', '2222-5555', 'nueva.a@test.local'], true);
    const c = company();
    check('COMP-01', 'BD: nombre, teléfono, correo y aprobación automática guardados', c.join('|') === 'Empresa A Editada|2222-5555|nueva.a@test.local|1|1', c.join('|'));
    check('COMP-01', 'is_active no cambió', c[3] === '1');
    await page.reload();
    check('COMP-01', 'tras recargar se ven los datos nuevos', await field(page, 'Nombre').inputValue() === 'Empresa A Editada'
      && await page.getByRole('switch', { name: 'Aprobación automática de pagos' }).getAttribute('aria-checked') === 'true');
    // is_active se re-lee del servidor: con is_active=0 en BD, guardar desde la UI no lo vuelve a 1.
    sql('UPDATE company SET is_active=0 WHERE id=1');
    await saveCompanyUI(page, ['Empresa A Editada 2', '2222-5555', 'nueva.a@test.local'], true);
    check('COMP-01', 'con is_active=0 en BD, guardar no lo cambia', sqlValue('SELECT is_active FROM company WHERE id=1') === '0' && sqlValue('SELECT name FROM company WHERE id=1') === 'Empresa A Editada 2');
    sql('UPDATE company SET is_active=1 WHERE id=1');
    await saveCompanyUI(page, ORIGINAL.slice(0, 3), false);
    check('COMP-01', 'restaurada desde la UI', company().join('|') === ORIGINAL.join('|'), company().join('|'));
    await context.close();
  },

  async 'COMP-02'() {
    const { context, page } = await login(browser, 'admin_a', 'Admin123');
    const actions = countActions(page);
    const scenarios = [
      ['nombre vacío', 'Nombre', '', 'Este campo es obligatorio.'],
      ['nombre de 51', 'Nombre', 'N'.repeat(51), 'Máximo 50 caracteres.'],
      ['correo inválido', 'Correo electrónico', 'correo-invalido', 'Ingresa un correo válido.'],
      ['teléfono con letras', 'Teléfono', '88AB1234', 'Solo se permiten números, espacios, + y -.'],
      ['teléfono de 13', 'Teléfono', '1234567890123', 'Máximo 12 caracteres.'],
    ];
    for (const [label, f, value, msg] of scenarios) {
      await page.goto(`${FRONT}/settings/company`);
      const input = field(page, f);
      if (value.length > 12 || value === '') {
        await input.fill(value);
        const typed = (await input.inputValue()).length;
        if (typed !== value.length) note('COMP-02', `${label}: el campo tiene maxlength y solo acepta ${typed} caracteres al escribir; se fuerza el valor para probar la validación`);
        if (typed !== value.length) await forceValue(input, value);
      } else {
        await input.fill(value);
      }
      await page.getByRole('button', { name: 'Guardar cambios' }).click();
      await sleep(800);
      const errs = await fieldErrors(page);
      check('COMP-02', `${label} → "${msg}"`, errs.includes(msg) && await input.getAttribute('aria-invalid') === 'true', errs.join(' / '));
    }
    check('COMP-02', 'ninguna llamada al servidor', actions.n === 0, `server actions: ${actions.n}`);
    check('COMP-02', 'BD sin cambios', company().join('|') === ORIGINAL.join('|'), company().join('|'));
    await context.close();
  },

  async 'COMP-03'() {
    const { context, page } = await login(browser, 'lector_a', 'Lector123');
    await page.goto(`${FRONT}/settings/company`);
    const disabled = await field(page, 'Nombre').isDisabled() && await field(page, 'Teléfono').isDisabled()
      && await field(page, 'Correo electrónico').isDisabled() && await page.getByRole('switch', { name: 'Aprobación automática de pagos' }).isDisabled();
    const saveBtn = await page.getByRole('button', { name: 'Guardar cambios' }).count();
    check('COMP-03', 'pantalla de solo lectura (campos deshabilitados, sin botón Guardar)', disabled && saveBtn === 0, `deshabilitados=${disabled}, botón=${saveBtn}`);
    await context.close();
    const t = await apiToken('lector_a', 'Lector123');
    const r = await api('PUT', '/companies/1', { token: t, body: { name: 'Hack', phoneNumber: '1', email: 'h@h.com', autoApprovalEnabled: true } });
    check('COMP-03', 'PUT /companies/1 con lector_a → 403', r.status === 403, `status ${r.status}`);
    check('COMP-03', 'BD sin cambios', company().join('|') === ORIGINAL.join('|'));
  },

  async 'COMP-04'() {
    const admin = await apiToken('admin_a', 'Admin123');
    // Regla de cobro de A (iniciada en el pasado) para que schedule tenga algo que generar.
    const r = await api('POST', '/payment-period-requests', { token: admin, body: { amount: 25000, startDate: '2026-12-01', daysToNextPayment: 30 } });
    check('COMP-04', 'preparación: regla de cobro creada (admin_a)', r.status === 201, `status ${r.status} ${r.text}`);
    const periodsA = () => sqlValue('SELECT COUNT(*) FROM payment_period WHERE company_id=1');
    console.log('   periodos de A tras crear la regla:', periodsA(), sql('SELECT * FROM payment_period WHERE company_id=1').map((x) => x.join('|')).join(' ; '));

    sql('UPDATE company SET is_active=0 WHERE id=1');
    check('COMP-04', 'Empresa A inactiva', sqlValue('SELECT is_active FROM company WHERE id=1') === '0');

    // (a) login y operación
    const { context, page } = await login(browser, 'operador_a', 'Oper123');
    check('COMP-04', '(a) operador_a inicia sesión con la empresa inactiva', new URL(page.url()).pathname === '/');
    await page.goto(`${FRONT}/students`);
    check('COMP-04', '(a) ve la lista de estudiantes', await page.getByText('Luis', { exact: false }).first().isVisible());
    await page.goto(`${FRONT}/grades`);
    await context.close();
    const op = await apiToken('operador_a', 'Oper123');
    const u = await api('PUT', '/grades/2', { token: op, body: { description: 'Segundo grado' } });
    check('COMP-04', '(a) puede escribir (PUT /grades/2 → 204)', u.status === 204, `status ${u.status}`);
    note('COMP-04', '⚠️ (a) CONFIRMADO: con la empresa inactiva los usuarios siguen entrando y operando.');

    // (e) match-pending sigue validando
    sql(`CALL insert_payment_request(1,'2026-12-01',150.00,1,'COMP04E');
      INSERT INTO message_extraction_result (company_id, amount, reference, date, extracted_at) VALUES (1,150.00,'COMP04E','2026-12-01',NOW());`);
    const sweep = await trigger('/payment-requests/match-pending', 'test-key-matching', 'Payment match sweep completed');
    const validated = sqlValue("SELECT is_validated FROM payment_request WHERE company_id=1 AND receipt_reference='COMP04E'");
    note('COMP-04', `(e) ${sweep} → solicitud COMP04E is_validated=${validated}`);
    check('COMP-04', '(e) la solicitud quedó validada y el resultado se consumió', validated === '1'
      && sqlValue("SELECT COUNT(*) FROM message_extraction_result WHERE reference='COMP04E'") === '0');
    note('COMP-04', '⚠️ (e) CONFIRMADO: match-pending sigue validando solicitudes de una empresa inactiva.');
    sql("DELETE FROM payment_request WHERE company_id=1 AND receipt_reference='COMP04E'");

    // (b) schedule no genera periodos
    const before = periodsA();
    const sch = await trigger('/payment-periods/schedule', 'test-key-scheduling', 'Payment period scheduling completed');
    note('COMP-04', `(b) ${sch}`);
    check('COMP-04', '(b) no se generó periodo para A (solo procesa B)', periodsA() === before && sch.includes('1 processed'), `periodos ${before} → ${periodsA()}`);

    // (c) auto-approve no la aprueba
    sql(`UPDATE company SET auto_approval_enabled=1 WHERE id=1;
      CALL insert_payment_request(1,'2026-12-01',200.00,1,'COMP04C');
      UPDATE payment_request SET is_validated=1 WHERE company_id=1 AND receipt_reference='COMP04C';`);
    const aa = await trigger('/payment-requests/auto-approve', 'test-key-auto-approval', 'Payment auto-approval completed');
    note('COMP-04', `(c) ${aa}`);
    check('COMP-04', '(c) la solicitud validada no se aprobó (sigue pendiente, sin pago)', aa.includes('0 processed')
      && sqlValue("SELECT COUNT(*) FROM payment_request WHERE receipt_reference='COMP04C'") === '1'
      && sqlValue('SELECT COUNT(*) FROM payment WHERE company_id=1') === '0');

    // Control: con la empresa activa sí se procesa.
    sql('UPDATE company SET is_active=1 WHERE id=1');
    const sch2 = await trigger('/payment-periods/schedule', 'test-key-scheduling', 'Payment period scheduling completed');
    const aa2 = await trigger('/payment-requests/auto-approve', 'test-key-auto-approval', 'Payment auto-approval completed');
    note('COMP-04', `control con A activa: ${sch2} | ${aa2}`);
    check('COMP-04', 'control: con A activa, schedule procesa 2 empresas', sch2.includes('2 processed'), sch2);
    check('COMP-04', 'control: con A activa, auto-approve aprueba la solicitud', aa2.includes('1 approved')
      && sqlValue("SELECT COUNT(*) FROM payment_receipt_reference WHERE receipt_reference='COMP04C'") === '1');
    console.log('   periodos de A con la empresa activa:', sql('SELECT * FROM payment_period WHERE company_id=1').map((x) => x.join('|')).join(' ; '));

    // Limpieza
    sql(`DELETE FROM payment_receipt_reference WHERE company_id=1; DELETE FROM payment WHERE company_id=1; DELETE FROM payment_request WHERE company_id=1;
      DELETE FROM payment_period WHERE company_id=1; DELETE FROM payment_period_request WHERE company_id=1;
      UPDATE company SET auto_approval_enabled=0, is_active=1 WHERE id=1;`);
    const left = sqlValue(`SELECT (SELECT COUNT(*) FROM payment)+(SELECT COUNT(*) FROM payment_request)+(SELECT COUNT(*) FROM payment_period)
      +(SELECT COUNT(*) FROM payment_period_request)+(SELECT COUNT(*) FROM payment_receipt_reference)+(SELECT COUNT(*) FROM message_extraction_result)`);
    check('COMP-04', 'limpieza: tablas de cobro vacías y Empresa A como al inicio', left === '0' && company().join('|') === ORIGINAL.join('|'), `filas ${left}, empresa ${company().join('|')}`);
    note('COMP-04', 'Inciso (d) (bot de WhatsApp y correo) no se ejecuta: bloque externo.');
  },
};

const start = process.argv[2] ?? 'COMP-01';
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
console.log('FIN COMP');
