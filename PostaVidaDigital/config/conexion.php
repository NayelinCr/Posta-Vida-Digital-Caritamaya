<?php
declare(strict_types=1);
const DB_HOST='127.0.0.1'; const DB_NAME='posta_vida_digital'; const DB_USER='root'; const DB_PASS='';
const ESTABLECIMIENTO='Puesto de Salud I-1 Caritamaya';
const COMUNIDADES=['Caritamaya','Tantamaco','Ccoccosani','Thunco','Culta'];
const BASE_URL='/PostaVidaDigital';
if(session_status()===PHP_SESSION_NONE){session_name('PVDSESSID');session_start();}
try {
 $pdo=new PDO('mysql:host='.DB_HOST.';dbname='.DB_NAME.';charset=utf8mb4',DB_USER,DB_PASS,[
  PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION,
  PDO::ATTR_DEFAULT_FETCH_MODE=>PDO::FETCH_ASSOC,
  PDO::ATTR_EMULATE_PREPARES=>false,
  PDO::MYSQL_ATTR_INIT_COMMAND=>"SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci"
 ]);
} catch(PDOException $e) { http_response_code(503); exit('No se pudo conectar con la base de datos local. Verifique MySQL y la importación de posta_caritamaya_v2.sql.'); }
function e($v):string{return htmlspecialchars((string)($v??''),ENT_QUOTES|ENT_SUBSTITUTE,'UTF-8');}
function requireLogin():void{if(empty($_SESSION['personal_id'])){header('Location: '.BASE_URL.'/index.php');exit;}}
function requireRole(array $roles):void{requireLogin();if(($_SESSION['rol']??'')!=='ADMIN'&&!in_array($_SESSION['rol']??'', $roles,true)){http_response_code(403);exit('<h1>Acceso restringido</h1><p>Su perfil no tiene permisos para este módulo. Solicite autorización al administrador.</p>');}}
function csrfToken():string{if(empty($_SESSION['csrf']))$_SESSION['csrf']=bin2hex(random_bytes(32));return $_SESSION['csrf'];}
function verifyCsrf():void{if(!hash_equals($_SESSION['csrf']??'',(string)($_POST['csrf']??''))){http_response_code(400);exit('Token CSRF inválido o vencido. Recargue la página e inténtelo nuevamente.');}}
function registrarAuditoria(PDO $pdo,string $tabla,string $accion,string $descripcion='',?string $id=null):void{
 $q=$pdo->prepare('INSERT INTO auditoria_iso27001(personal_id,usuario,tabla_afectada,accion,registro_id,descripcion,ip) VALUES(?,?,?,?,?,?,?)');
 $q->execute([$_SESSION['personal_id']??null,$_SESSION['usuario']??'sistema',$tabla,$accion,$id,$descripcion,$_SERVER['REMOTE_ADDR']??'local']);
}
function currentStaffId():int{return (int)($_SESSION['personal_id']??0);}
function pacientesSelect(PDO $pdo):array{return $pdo->query("SELECT paciente_id,dni,nombres,apellidos,comunidad FROM paciente ORDER BY apellidos,nombres")->fetchAll();}
function personalSelect(PDO $pdo):array{return $pdo->query("SELECT personal_id,nombres,apellidos,rol FROM personal_salud WHERE activo=1 ORDER BY apellidos,nombres")->fetchAll();}
function selectPaciente(array $pacientes,string $name='paciente_id',?int $selected=null):string{
 $h='<select name="'.e($name).'" required><option value="">Seleccione paciente…</option>';
 foreach($pacientes as $p){$id=(int)$p['paciente_id'];$label=$p['dni'].' — '.$p['apellidos'].', '.$p['nombres'].' ('.$p['comunidad'].')';$h.='<option value="'.$id.'"'.($selected===$id?' selected':'').'>'.e($label).'</option>';}
 return $h.'</select>';
}
function selectPersonal(array $personal,string $name='personal_id',?int $selected=null):string{
 $h='<select name="'.e($name).'" required><option value="">Seleccione responsable…</option>';
 foreach($personal as $p){$id=(int)$p['personal_id'];$label=$p['apellidos'].', '.$p['nombres'].' — '.$p['rol'];$h.='<option value="'.$id.'"'.($selected===$id?' selected':'').'>'.e($label).'</option>';}
 return $h.'</select>';
}
