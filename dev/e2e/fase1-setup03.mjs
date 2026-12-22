// SETUP-03: datos operativos mínimos creados desde el frontend con admin_a.
import { newBrowser, login, check, sql, FRONT } from './lib.mjs';

const browser = await newBrowser();
const { page } = await login(browser, 'admin_a', 'Admin123');
check('SETUP-03', 'sesión admin_a', new URL(page.url()).pathname === '/');

const esc = (s) => s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
const field = (label) => page.getByLabel(new RegExp(`^${esc(label)}\\s*\\*?$`));

async function toast(text) {
  await page.getByText(text, { exact: false }).first().waitFor({ timeout: 20000 });
}

async function selectOption(label, option) {
  await field(label).click();
  await page.getByRole('option', { name: option, exact: true }).click();
}

// Rutas (diálogo)
for (const [name, desc] of [['Ruta Norte', 'Recorrido norte'], ['Ruta Sur', 'Recorrido sur']]) {
  await page.goto(`${FRONT}/routes`);
  await page.getByRole('button', { name: 'Nueva ruta' }).first().click();
  await field('Nombre').fill(name);
  await field('Descripción').fill(desc);
  await page.getByRole('button', { name: 'Guardar' }).click();
  await toast('Ruta creada.');
  await page.getByRole('dialog').waitFor({ state: 'hidden' });
  check('SETUP-03', `ruta "${name}" en lista`, await page.getByText(name, { exact: true }).first().isVisible());
}

// Grados (diálogo)
for (const name of ['Primer grado', 'Segundo grado']) {
  await page.goto(`${FRONT}/grades`);
  await page.getByRole('button', { name: 'Nuevo grado' }).first().click();
  await field('Nombre del grado').fill(name);
  await page.getByRole('button', { name: 'Guardar' }).click();
  await toast('Grado creado.');
  await page.getByRole('dialog').waitFor({ state: 'hidden' });
  check('SETUP-03', `grado "${name}" en lista`, await page.getByText(name, { exact: true }).first().isVisible());
}

// Vehículos (página)
for (const v of [
  ['ABC-101', 'Toyota', 'Coaster', '2020', '30', '50000', '2021-01-15'],
  ['ABC-102', 'Nissan', 'Civilian', '2019', '25', '80000', '2020-06-01'],
]) {
  await page.goto(`${FRONT}/vehicles/new`);
  await field('Placa').fill(v[0]);
  await field('Marca').fill(v[1]);
  await field('Modelo').fill(v[2]);
  await field('Año de fabricación').fill(v[3]);
  await field('Capacidad (pasajeros)').fill(v[4]);
  await field('Kilometraje').fill(v[5]);
  await field('Fecha de adquisición').fill(v[6]);
  await page.getByRole('button', { name: 'Registrar vehículo' }).click();
  await toast('Vehículo registrado.');
  await page.waitForURL(`${FRONT}/vehicles`);
  check('SETUP-03', `vehículo ${v[0]} en lista`, await page.getByText(v[0], { exact: true }).first().isVisible());
}

// Empleados (página): uno conductor con licencia
for (const e of [
  { name: 'Carlos', last: 'Chofer Mora', id: '300000001', phone: '88880001', email: 'carlos@test.local', hire: '2024-01-10', lic: 'LIC-001', exp: '2028-12-31' },
  { name: 'Ana', last: 'Asistente Rojas', id: '300000002', phone: '88880002', email: 'ana@test.local', hire: '2024-02-01' },
]) {
  await page.goto(`${FRONT}/employees/new`);
  await field('Nombre').fill(e.name);
  await field('Apellidos').fill(e.last);
  await field('Identificación').fill(e.id);
  await field('Teléfono').fill(e.phone);
  await field('Correo electrónico').fill(e.email);
  await field('Fecha de ingreso').fill(e.hire);
  if (e.lic) {
    await field('Es conductor').click();
    await field('Número de licencia').fill(e.lic);
    await field('Vencimiento de la licencia').fill(e.exp);
  }
  await page.getByRole('button', { name: 'Registrar empleado' }).click();
  await toast('Empleado registrado.');
  await page.waitForURL(/\/employees\/\d+/);
  check('SETUP-03', `empleado ${e.name} creado`, true, page.url());
}

// Estudiantes: 5 activos (uno sin cédula) y 1 inactivo
const students = [
  ['Luis', 'Uno Pérez', '400000001', 'Ruta Norte', 'Primer grado', true],
  ['María', 'Dos Gómez', '400000002', 'Ruta Norte', 'Segundo grado', true],
  ['Pedro', 'Tres Vargas', '400000003', 'Ruta Sur', 'Primer grado', true],
  ['Sofía', 'Cuatro Solís', '400000004', 'Ruta Sur', 'Segundo grado', true],
  ['Diego', 'Cinco Castro', '', 'Ruta Norte', 'Primer grado', true],
  ['Laura', 'Seis Inactiva', '400000006', 'Ruta Sur', 'Segundo grado', false],
];
for (const [name, last, doc, route, grade, active] of students) {
  await page.goto(`${FRONT}/students/new`);
  await field('Nombre').fill(name);
  await field('Apellidos').fill(last);
  if (doc) await field('Identificación').fill(doc);
  await field('Dirección').fill('San José');
  await selectOption('Ruta', route);
  await selectOption('Grado', grade);
  if (!active) await field('Estudiante activo').click();
  await page.getByRole('button', { name: 'Registrar estudiante' }).click();
  await toast('Estudiante registrado.');
  await page.waitForURL(/\/students\/\d+/);
  check('SETUP-03', `estudiante ${name} creado`, true, page.url());
}

await browser.close();

// Verificación en BD
const dump = (title, q) => {
  console.log(`--- ${title}`);
  for (const r of sql(q)) console.log(r.join(' | '));
};
dump('route', 'SELECT * FROM route WHERE company_id=1');
dump('grade', 'SELECT * FROM grade WHERE company_id=1');
dump('vehicle', 'SELECT * FROM vehicle WHERE company_id=1');
dump('employee', 'SELECT * FROM employee WHERE company_id=1');
dump('driver', 'SELECT * FROM driver WHERE company_id=1');
dump('personal_data', 'SELECT * FROM personal_data WHERE company_id=1');
dump('student', 'SELECT * FROM student WHERE company_id=1');
