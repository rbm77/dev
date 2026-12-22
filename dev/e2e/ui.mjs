// Helpers de interacción con el frontend (formularios, toasts, diálogos).
import { FRONT } from './lib.mjs';

const esc = (s) => s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');

export const field = (page, label) => page.getByLabel(new RegExp(`^${esc(label)}\\s*\\*?$`));

export async function toast(page, text, timeout = 20000) {
  const t = page.locator('[data-sonner-toast]').filter({ hasText: text }).first();
  await t.waitFor({ timeout });
  return (await t.textContent())?.trim();
}

// Espera cualquier toast y devuelve su texto.
export async function anyToast(page, timeout = 20000) {
  const t = page.locator('[data-sonner-toast]').first();
  await t.waitFor({ timeout });
  return (await t.textContent())?.trim();
}

export async function selectOption(page, label, option) {
  await field(page, label).click();
  await page.getByRole('option', { name: option, exact: true }).click();
}

// Registra un vehículo desde /vehicles/new. Devuelve el texto del toast.
export async function createVehicleUI(page, plate) {
  await page.goto(`${FRONT}/vehicles/new`);
  await field(page, 'Placa').fill(plate);
  await field(page, 'Marca').fill('Hyundai');
  await field(page, 'Modelo').fill('County');
  await field(page, 'Año de fabricación').fill('2018');
  await field(page, 'Capacidad (pasajeros)').fill('20');
  await field(page, 'Kilometraje').fill('1000');
  await field(page, 'Fecha de adquisición').fill('2022-03-01');
  await page.getByRole('button', { name: 'Registrar vehículo' }).click();
  return anyToast(page);
}

// En una página de detalle pulsa "Eliminar" y confirma. Devuelve el texto del toast.
export async function deleteFromDetail(page, url) {
  await page.goto(url);
  await page.getByRole('button', { name: 'Eliminar', exact: true }).first().click();
  await page.getByRole('alertdialog').getByRole('button', { name: 'Eliminar' }).click();
  return anyToast(page);
}

// Cuenta las llamadas a Server Actions que hace la página.
export function countActions(page) {
  const counter = { n: 0 };
  page.on('request', (req) => {
    if (req.method() === 'POST' && req.headers()['next-action']) counter.n++;
  });
  return counter;
}
