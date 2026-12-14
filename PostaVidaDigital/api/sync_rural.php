<?php
declare(strict_types=1);
require_once __DIR__.'/../config/conexion.php';
header('Content-Type: application/json; charset=utf-8');
function jsonFail(int $status,string $message):never{http_response_code($status);echo json_encode(['ok'=>false,'error'=>$message],JSON_UNESCAPED_UNICODE);exit;}
requireLogin();
if($_SERVER['REQUEST_METHOD']!=='POST')jsonFail(405,'Método no permitido.');
$token=$_SERVER['HTTP_X_CSRF_TOKEN']??'';
if(!hash_equals($_SESSION['csrf']??'',(string)$token))jsonFail(403,'Token CSRF inválido.');
$body=json_decode(file_get_contents('php://input'),true);
$items=$body['items']??null;
if(!is_array($items)||count($items)>100)jsonFail(400,'El lote debe contener entre 1 y 100 registros.');
$allowed=['paciente'=>['dni','nombres','apellidos','fecha_nacimiento','sexo','comunidad','sisfoh','telefono','direccion'],'cita'=>['paciente_id','personal_id','fecha_cita','hora_cita','especialidad','motivo','estado'],'triaje'=>['cita_id','paciente_id','personal_id','peso','talla','temperatura','presion_arterial','frecuencia_cardiaca','saturacion_o2','nivel_prioridad','observaciones']];
$routes=['pacientes'=>'paciente','citas'=>'cita','triaje'=>'triaje'];$accepted=0;
try{$pdo->beginTransaction();foreach($items as $i=>$item){
 if(!is_array($item)||!isset($item['url'])||!is_string($item['url']))throw new DomainException("URL inválida en el registro ".($i+1));
 $path=parse_url($item['url'],PHP_URL_PATH);if(!is_string($path))throw new DomainException("Ruta inválida en el registro ".($i+1));
 if(!preg_match('~/modules/([^/]+)/index\.php$~',$path,$m))throw new DomainException('Ruta de módulo no permitida.');
 $table=$routes[$m[1]]??null;if(!$table)throw new DomainException('Módulo no sincronizable.');
 $data=$item['data']??null;if(!is_array($data))throw new DomainException('Datos del registro inválidos.');
 unset($data['csrf'],$data['action']);$cols=array_values(array_intersect(array_keys($data),$allowed[$table]));
 if(!$cols)throw new DomainException('No hay campos válidos para sincronizar.');
 if($table==='paciente'&&!preg_match('/^[0-9]{8}$/',(string)($data['dni']??'')))throw new DomainException('El DNI debe contener exactamente 8 dígitos.');
 if($table==='paciente'&&!in_array($data['comunidad']??'',COMUNIDADES,true))throw new DomainException('Comunidad no válida.');
 if($table==='triaje'){
  $cq=$pdo->prepare('SELECT paciente_id FROM cita WHERE cita_id=? AND estado=\'PROGRAMADA\'');$cq->execute([(int)($data['cita_id']??0)]);$cita=$cq->fetch();
  if(!$cita)throw new DomainException('La cita vinculada al triaje ya no está programada.');
  $data['paciente_id']=(int)$cita['paciente_id'];
  $sp=(int)($data['saturacion_o2']??0);$temp=(float)($data['temperatura']??0);$fc=(int)($data['frecuencia_cardiaca']??0);
  if($sp<50||$sp>100||$temp<34||$temp>43||$fc<20||$fc>250)throw new DomainException('Signos vitales fuera del rango permitido.');
  $data['nivel_prioridad']=($sp<85||$temp>=39||$fc>125||$fc<45)?'ROJO - Emergencia':(($sp<=88||($temp>=37.8&&$temp<39)||$fc>105)?'AMARILLO - Urgencia':'VERDE - Estándar');
  $cols=array_values(array_intersect(array_keys($data),$allowed[$table]));
 }
 $vals=[];foreach($cols as $c)$vals[]=$data[$c]!==''?$data[$c]:null;
 $sql="INSERT INTO `$table` (`".implode('`,`',$cols)."`) VALUES (".implode(',',array_fill(0,count($cols),'?')).")";$pdo->prepare($sql)->execute($vals);
 registrarAuditoria($pdo,$table,'SYNC','Registro sincronizado desde cola offline',(string)$pdo->lastInsertId());$accepted++;
}$pdo->commit();echo json_encode(['ok'=>true,'accepted'=>$accepted],JSON_UNESCAPED_UNICODE);
}catch(DomainException $e){if($pdo->inTransaction())$pdo->rollBack();jsonFail(422,$e->getMessage());}
catch(PDOException $e){if($pdo->inTransaction())$pdo->rollBack();jsonFail($e->getCode()==='23000'?422:500,$e->getCode()==='23000'?'Conflicto de integridad: el registro puede estar duplicado o referenciar datos inexistentes.':'Error de base de datos al sincronizar.');}
catch(Throwable $e){if($pdo->inTransaction())$pdo->rollBack();jsonFail(500,'Error interno al sincronizar el lote.');}
