<?php
require_once __DIR__.'/config/conexion.php';
if(!empty($_SESSION['personal_id']))registrarAuditoria($pdo,'autenticacion','LOGOUT','Cierre de sesión');
$_SESSION=[];if(ini_get('session.use_cookies')){$p=session_get_cookie_params();setcookie(session_name(),'',time()-42000,$p['path'],$p['domain'],$p['secure'],$p['httponly']);}
session_destroy();header('Location: '.BASE_URL.'/index.php');exit;
