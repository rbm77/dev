import { api, apiToken } from './lib.mjs';
const t = await apiToken('operador_a', 'Oper123');
const puts = ['/users/3','/roles/3/permissions','/payments/1','/expenses/1','/fuel-expenses/1','/maintenance-expenses/1','/salary-expenses/1','/incident-expenses/1','/vacation/1','/periodic-exemptions/1','/specific-exemptions/1','/payment-period-requests/1','/custom-transports/1','/users/critical-process'];
for (const p of puts) {
  const body = p.endsWith('permissions') || p.endsWith('critical-process') ? [] : {};
  const r = await api('PUT', p, { token: t, body });
  console.log(p, r.status, r.text.slice(0, 400));
}
