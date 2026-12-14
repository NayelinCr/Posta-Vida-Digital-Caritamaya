# 🏥 Posta Vida Digital — V3.0 Enterprise

**Sistema TIC de Gestión Clínica y Administrativa Integral (Arquitectura Híbrida Offline-First)**  
Implementado para el **Puesto de Salud I-1 Caritamaya** (Microred Ácora — Red de Salud Puno, Perú | Altitud: **3,852 m s.n.m.**).

> **Curso:** Gestión de Proyectos TICs (`EST315` — Ciclo VI)  
> **Institución:** Universidad Nacional del Altiplano (UNA Puno) — Facultad de Ingeniería Estadística e Informática (FIEI)  
> **Docente:** Ing. Renzo Apaza Cutipa | **Semestre:** 2026-II  
> **Equipo Ejecutor:** **INNOVATIC**

---

## 1. Problemática Rural y Justificación (Cero Empapelamiento)

El **Puesto de Salud I-1 Caritamaya**, ubicado a **3,852 m s.n.m.** en el altiplano puneño, brinda atención primaria a más de 3,500 pobladores distribuidos en cinco sectores rurales: **Caritamaya (Sede), Tantamaco, Ccoccosani, Thunco y Culta**.

Antes de la digitalización, la operación dependía exclusivamente de cuadernos físicos y fichas sueltas, generando:
* **Demoras críticas:** Hasta 25 minutos en la búsqueda manual de historias clínicas por paciente.
* **Carga administrativa excesiva:** ~45 horas mensuales invertidas en transcribir manualmente los registros diarios al formato estadístico obligatorio **HIS-MINSA**.
* **Vulnerabilidad geográfica:** Cortes frecuentes de suministro eléctrico y ausencia o intermitencia de conectividad a Internet, lo que inviabiliza los sistemas dependientes 100 % de la nube.

**Posta Vida Digital V3.0 Enterprise** erradica el empapelamiento reduciendo la búsqueda clínica a **< 30 segundos**, automatizando el triaje ajustado a la altura y garantizando continuidad operativa total sin conexión a Internet.

---

## 2. Arquitectura Híbrida Offline-First y Estándares

El sistema implementa una arquitectura distribuida alineada a los niveles **PMIS Nivel 2 (Red Local Intranet)** y **PMIS Nivel 3 (Sincronización Centralizada)**:

* **Nodo Local Intranet (XAMPP):** Servidor principal en la posta médica (`Apache + PHP 8.2 + MySQL/MariaDB utf8mb4`) accesible desde laptops, tablets y smartphones mediante Wi-Fi local sin consumir datos móviles.
* **Motor Offline-First (`assets/js/app.js` + `api/sync_rural.php`):** Si ocurre una caída de red o desconexión del servidor durante la atención, el navegador intercepta el formulario, almacena la transacción en `localStorage` con indicador visual en vivo y la sincroniza automáticamente mediante transacciones PDO atomizadas en cuanto se restablece la conexión.
* **Triaje Inteligente de Altura (`ISO/IEC 25010`):** Cálculo automático en tiempo real del **IMC** y clasificación por **Semáforo Clínico ajustado a 3,852 m s.n.m.** (`ROJO - Emergencia` si $SpO_2 < 85\%$, `AMARILLO - Urgencia` si $SpO_2$ entre $85\%$ y $88\%$, `VERDE - Estándar` si $SpO_2 \ge 89\%$), priorizando la cola médica por gravedad.
* **Seguridad y Auditoría Forense (`ISO/IEC 27001`):** Autenticación con hash criptográfico `Bcrypt`, control de acceso basado en 8 roles (**RBAC**), protección CSRF, respaldo SQL en 1 clic (`api/backup_sql.php`) y tabla inmutable `auditoria_iso27001` alimentada automáticamente por `TRIGGER`s en MySQL.
* **Reportería Oficial HIS-MINSA Offline (`CR-003`):** Generación e impresión local en PDF del formato diario oficial del MINSA con códigos **CIE-10**, clasificación socioeconómica **SISFOH**, sello de integridad **SHA-256** y código **QR SVG** generado 100 % sin Internet.

---

## 3. Estructura del Repositorio

```text
Posta-Vida-Digital-Caritamaya/
├── README.md                              # Documentación técnica y guía de despliegue
├── docs/                                  # Expediente integral PMBOK / PM4DEV (Archivos 01 al 10 + Excel Cierre)
└── PostaVidaDigital/                      # Código fuente V3.0 Enterprise (PHP 8 + MySQL + JS)
    ├── index.php                          # Inicio de sesión RBAC (ISO/IEC 27001)
    ├── logout.php                         # Cierre de sesión auditado
    ├── dashboard.php                      # Panel epidemiológico, KPIs por sector y alertas de stock
    ├── VERSION_V3.0.txt                   # Registro de mejoras de la versión Enterprise
    ├── README_INSTALACION.txt             # Guía rápida de instalación local
    ├── api/
    │   ├── sync_rural.php                 # Endpoint JSON de sincronización Offline -> MySQL
    │   └── backup_sql.php                 # Exportación completa de respaldo .sql en 1 clic
    ├── assets/
    │   ├── css/estilos.css                # Sistema de diseño Clinical Dark Mode + reglas @media print
    │   └── js/app.js                      # Motor Offline-First, cola localStorage, Toasts y validaciones
    ├── config/
    │   └── conexion.php                   # Conexión PDO utf8mb4, control RBAC y helper de auditoría
    ├── database/
    │   └── posta_caritamaya_v2.sql        # Esquema de 13 entidades, Triggers ISO 27001, Vista HIS y datos reales
    ├── includes/
    │   ├── header.php                     # Barra superior con monitor de red y controles de cola offline
    │   └── footer.php                     # Pie de página institucional
    └── modules/
        ├── pacientes/index.php            # Padrón nominal con DNI (8 dígitos), sector rural y SISFOH
        ├── citas/index.php                # Programación y control de citas por especialidad
        ├── triaje/index.php               # Triaje inteligente con cálculo IMC y semáforo de altura
        ├── atencion/index.php             # Consulta médica con catálogo CIE-10 altoandino
        ├── medicamentos/index.php         # Kardex de farmacia rural con alertas de stock y vencimiento
        ├── vacunas/index.php              # Inmunizaciones ESNI, Control CRED y Pediatría
        ├── emergencias/index.php          # Registro y atención de urgencias/emergencias
        ├── referencias/index.php          # Referencias Hospital Regional, Obstetricia, Odontología y Extramural
        ├── reportes/index.php             # Generador oficial PDF HIS-MINSA con QR local y SHA-256 (CR-003)
        └── auditoria/index.php            # Visor forense inmutable ISO/IEC 27001
