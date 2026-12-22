import fs from 'node:fs';
const p = 'casos-de-prueba-integracion.md';
let s = fs.readFileSync(p, 'utf8');
for (const id of ['COMP-01','COMP-02','COMP-03','COMP-04','CRIT-01','CRIT-02','CRIT-03','CRIT-04','CRIT-05','CRIT-06','CRIT-07','CRIT-08'])
  s = s.replace(`- [ ] **${id}**`, `- [x] **${id}**`);
s = s.replace(/\| 5 COMP \| 4 \|[^\n]*/, '| 5 COMP | 4 | 4 | 3 | 0 | ⚠️ COMP-04 confirmado en (a) login y operación con empresa inactiva y (e) match-pending sigue validando; (b) y (c) correctos. Inciso (d) no ejecutado (externo). Hallazgo previo: solo corría 1 de 6 TriggerWorker (corregido con aprobación). |');
s = s.replace(/\| 8 CRIT \| 8 \|[^\n]*/, '| 8 CRIT | 8 | 8 | 6 | 0 | ⚠️ confirmados: CRIT-05 (quitarse a sí mismo; lista solo con inactivos aceptada), CRIT-08. ⚠️ CRIT-07 NO reproducido: la API responde 204 (UseAffectedRows=false). |');
fs.writeFileSync(p, s);
