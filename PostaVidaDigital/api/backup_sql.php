<?php
require_once __DIR__.'/../config/conexion.php';requireLogin();requireRole(['ADMIN']);
if(!function_exists('exec')){http_response_code(503);exit('La función exec está deshabilitada; habilite respaldo mediante mysqldump en php.ini.');}
$bin='C:\\xampp\\mysql\\bin\\mysqldump.exe';
if(!is_file($bin)){http_response_code(503);exit('No se encontró C:\\xampp\\mysql\\bin\\mysqldump.exe.');}
$cmd='"'.$bin.'" --host='.escapeshellarg(DB_HOST).' --user='.escapeshellarg(DB_USER).' --default-character-set=utf8mb4 --single-transaction --routines --triggers '.escapeshellarg(DB_NAME);
header('Content-Type: application/sql; charset=utf-8');header('Content-Disposition: attachment; filename="posta_vida_digital_'.date('Ymd_His').'.sql"');
passthru($cmd,$status);registrarAuditoria($pdo,'base_datos','BACKUP','Respaldo SQL solicitado');if($status!==0)error_log('mysqldump finalizó con código '.$status);
