// Agrega SET v_affected = ROW_COUNT() tras la sentencia principal y SELECT v_affected tras el COMMIT.
import fs from 'node:fs';
const file = process.argv[2], out = process.argv[3];
let s = fs.readFileSync(file, 'utf8');
const main = {
  update_employee: /UPDATE employee\b/, update_user: /UPDATE user\b/, update_own_user: /UPDATE user\b/,
  update_maintenance: /UPDATE `maintenance`/, update_custom_transport: /UPDATE `custom_transport`/,
  update_fuel_expense: /UPDATE `fuel_expense`/, update_maintenance_expense: /UPDATE `maintenance_expense`/,
  update_salary_expense: /UPDATE `salary_expense`/, update_incident_expense: /UPDATE `incident_expense`/,
  complete_maintenance: /UPDATE `maintenance`/, complete_custom_transport: /UPDATE `custom_transport`/,
  delete_employee: /DELETE FROM employee\b/, delete_user: /DELETE FROM user\b/,
  delete_maintenance: /DELETE FROM `maintenance`/, delete_custom_transport: /DELETE FROM `custom_transport`/,
};
const blocks = [];
for (const [name, rx] of Object.entries(main)) {
  const start = s.indexOf(`PROCEDURE \`${name}\`(`);
  const end = s.indexOf('END ;;', start);
  if (start < 0 || end < 0) throw new Error(`no encontrado ${name}`);
  let body = s.slice(start, end);
  if (body.includes('v_affected')) throw new Error(`${name} ya tiene v_affected`);
  if ((body.match(/COMMIT;/g) || []).length !== 1) throw new Error(`${name}: COMMIT no es único`);
  if ((body.match(/\bDECLARE\b(?! EXIT)/g) || []).length) throw new Error(`${name}: tiene otras variables`);
  body = body.replace(/\)\r\nBEGIN\r\n/, ')\r\nBEGIN\r\n    DECLARE v_affected INT DEFAULT 0;\r\n\r\n');
  const m = rx.exec(body);
  if (!m) throw new Error(`${name}: sentencia principal no encontrada`);
  const semi = body.indexOf(';', m.index);
  body = body.slice(0, semi + 1) + '\r\n\r\n    SET v_affected = ROW_COUNT();' + body.slice(semi + 1);
  body = body.replace('COMMIT;', 'COMMIT;\r\n\r\n    SELECT v_affected AS affected_rows;');
  if (!body.includes('DECLARE v_affected')) throw new Error(`${name}: no se insertó DECLARE`);
  s = s.slice(0, start) + body + s.slice(end);
  // Bloque completo del dump (DROP ... CREATE ... restauración de variables) para aplicarlo a la BD.
  const dropAt = s.lastIndexOf(`/*!50003 DROP PROCEDURE IF EXISTS \`${name}\` */;`, start);
  let next = s.indexOf('/*!50003 DROP ', s.indexOf('END ;;', start));
  if (next < 0) next = s.indexOf('/*!40', s.indexOf('END ;;', start));
  blocks.push(s.slice(dropAt, next));
}
fs.writeFileSync(file, s);
fs.writeFileSync(out, blocks.join('\r\n'));
console.log('procedimientos modificados:', blocks.length);
