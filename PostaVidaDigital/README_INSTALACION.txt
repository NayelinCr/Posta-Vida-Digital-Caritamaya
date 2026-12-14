POSTA VIDA DIGITAL V3.0 — P.S. I-1 CARITAMAYA
================================================
REQUISITOS
- XAMPP para Windows con PHP 8.2+, Apache y MySQL/MariaDB con InnoDB.
- Extensiones PHP PDO MySQL y mbstring.
- Para respaldo SQL: C:\xampp\mysql\bin\mysqldump.exe y exec/passthru habilitados.

INSTALACIÓN LIMPIA (4 PASOS)
1. Copie la carpeta PostaVidaDigital en C:\xampp\htdocs\.
2. Abra XAMPP e inicie Apache y MySQL.
3. Entre a http://localhost/phpmyadmin y ejecute/importa database/posta_caritamaya_v2.sql. El script crea la base posta_vida_digital.
4. Abra http://localhost/PostaVidaDigital/ e ingrese con admin / Caritamaya2026*.

CUENTAS DEMO
admin, medico01, enfermera01, farmacia01, obstetra01, odontologo01, pediatra01 y estadistica01.
Contraseña demo común: Caritamaya2026*
Todas las cuentas y pacientes precargados son ficticios; no representan trabajadores ni pacientes reales.

RED LOCAL
Permita Apache en el firewall de Windows y desde dispositivos conectados al mismo Wi-Fi ingrese a:
http://IP-LAN-DEL-SERVIDOR/PostaVidaDigital/
El equipo servidor debe permanecer encendido. No requiere internet para operar la aplicación una vez instalada.

FUNCIONES Y LIMITACIONES
- RBAC básico por rol en navegación y servidor; ADMIN acceso total y FARMACIA limitado a farmacia, dashboard y reportes.
- CSRF en formularios POST y consultas PDO preparadas.
- Cola offline local habilitada para pacientes, citas y triaje. Sincroniza al recuperar el acceso al servidor. Los conflictos HTTP no se almacenan como fallos de red.
- Triaje usa los umbrales expresados en el requerimiento; no son un protocolo clínico validado para altitud. No usar para decisiones asistenciales reales sin aprobación formal de la autoridad sanitaria.
- Los datos demo de atenciones clínicas son demostrativos y deben eliminarse antes de cualquier piloto.
- HIS-MINSA implementa filtro por fecha/comunidad, vista consolidada, SHA-256 e impresión local. No genera un QR oficial verificable; no se debe presentar el sello SHA-256 como firma digital institucional.
- Respaldo SQL depende de mysqldump local y de que el servidor PHP permita exec/passthru.
- La bitácora de auditoría es trazable mediante triggers, pero la inmutabilidad fuerte requiere permisos MySQL separados, almacenamiento append-only y controles de administración fuera de esta aplicación.

SEGURIDAD
Cambie las claves demo antes de cualquier piloto. Limite la intranet a dispositivos autorizados, aplique copias de seguridad protegidas y no exponga XAMPP directamente a internet. Este paquete es una base de desarrollo/prueba, no una certificación ISO ni un producto clínico validado.
