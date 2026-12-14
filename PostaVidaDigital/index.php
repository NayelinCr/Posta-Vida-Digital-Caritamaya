<?php
require_once __DIR__.'/config/conexion.php';
if(!empty($_SESSION['personal_id'])){header('Location: dashboard.php');exit;}
$error='';
if($_SERVER['REQUEST_METHOD']==='POST'){
 verifyCsrf(); $u=trim($_POST['usuario']??''); $p=$_POST['clave']??'';
 $q=$pdo->prepare('SELECT * FROM personal_salud WHERE usuario=? AND activo=1');$q->execute([$u]);$staff=$q->fetch();
 if($staff && password_verify($p,$staff['password_hash'])){
  session_regenerate_id(true); $_SESSION['personal_id']=(int)$staff['personal_id'];$_SESSION['usuario']=$staff['usuario'];$_SESSION['rol']=$staff['rol'];
  registrarAuditoria($pdo,'autenticacion','LOGIN_OK','Inicio de sesión correcto');
  header('Location: dashboard.php');exit;
 }
 $a=$pdo->prepare("INSERT INTO auditoria_iso27001(usuario,tabla_afectada,accion,descripcion,ip) VALUES(?, 'autenticacion','LOGIN_FAIL','Credenciales no válidas',?)");
 $a->execute([$u,$_SERVER['REMOTE_ADDR']??'local']);$error='Usuario o contraseña incorrectos.';
}
?><!doctype html><html lang="es"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Ingreso | Posta Vida Digital</title><link rel="stylesheet" href="assets/css/estilos.css"></head><body class="login-page"><main class="login-card"><div class="logo">PV</div><h1>Posta Vida Digital</h1><p><?=e(ESTABLECIMIENTO)?> · Microred Ácora</p><?php if($error):?><div class="alert err"><?=e($error)?></div><?php endif?><form method="post"><input type="hidden" name="csrf" value="<?=e(csrfToken())?>"><label>Usuario</label><input name="usuario" autocomplete="username" required><label>Contraseña</label><input type="password" name="clave" autocomplete="current-password" required><button class="btn">Ingresar</button></form><p class="hint">Cuenta inicial de demostración: admin / Caritamaya2026*</p></main></body></html>