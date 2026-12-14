<?php
require_once __DIR__.'/../../config/conexion.php'; requireLogin();requireRole(['ADMIN', 'MEDICO', 'ENFERMERA', 'OBSTETRA', 'ODONTOLOGO', 'PEDIATRA', 'ESTADISTICA']);
$titulo='Gestión de pacientes'; $subtitulo='Registro y consulta de información del P.S. I-1 Caritamaya';
$fields=[['dni','DNI','text'],['nombres','Nombres','text'],['apellidos','Apellidos','text'],['fecha_nacimiento','Nacimiento','date'],['sexo','Sexo','enum:Masculino|Femenino|Otro'],['comunidad','Comunidad','comunidad'],['sisfoh','SISFOH','enum:Pobre Extremo|Pobre|No Pobre'],['telefono','Teléfono','text'],['direccion','Dirección','text']]; $table='paciente'; $pk='paciente_id'; $msg='';
if($_SERVER['REQUEST_METHOD']==='POST'){verifyCsrf();$action=$_POST['action']??'save';
try {
 if($action==='delete'){requireRole(['ADMIN']);$q=$pdo->prepare("DELETE FROM `$table` WHERE `$pk`=?");$q->execute([(int)$_POST['id']]);registrarAuditoria($pdo,$table,'DELETE','Eliminación desde módulo',$_POST['id']);$msg='Registro eliminado.';}
 else {
  $cols=[];$vals=[];
  foreach($fields as $f){$v=trim($_POST[$f[0]]??'');if($v==='')$v=null;
   if($f[0]==='dni'&&!preg_match('/^[0-9]{8}$/',(string)$v))throw new RuntimeException('El DNI debe contener exactamente 8 dígitos.');
   $cols[]=$f[0];$vals[]=$v;
  }
  if($table==='triaje'){$sp=(float)($_POST['saturacion_o2']??0);$temp=(float)($_POST['temperatura']??0);$fc=(int)($_POST['frecuencia_cardiaca']??0);if($sp<50||$sp>100||$temp<34||$temp>43||$fc<20||$fc>250)throw new RuntimeException('Signos vitales fuera del rango de captura permitido.');}
  $sql="INSERT INTO `$table` (`".implode('`,`',$cols)."`) VALUES (".implode(',',array_fill(0,count($cols),'?')).")";
  $q=$pdo->prepare($sql);$q->execute($vals);registrarAuditoria($pdo,$table,'INSERT','Alta desde módulo',(string)$pdo->lastInsertId());$msg='Registro guardado correctamente.';
 }
} catch(Throwable $ex){$msg='No se pudo completar: '.$ex->getMessage();}
}
$rows=$pdo->query("SELECT * FROM `$table` ORDER BY `$pk` DESC LIMIT 250")->fetchAll();
include __DIR__.'/../../includes/header.php';
?>
<?php if($msg):?><div class="alert <?=str_starts_with($msg,'No se pudo')?'err':'ok'?>"><?=e($msg)?></div><?php endif?>
<form method="post" class="form" data-offline="true"><input type="hidden" name="csrf" value="<?=e(csrfToken())?>"><input type="hidden" name="action" value="save"><h2>Nuevo registro</h2><div class="form-grid">
<?php foreach($fields as [$name,$label,$type]):?><div><label><?=e($label)?></label>
<?php if(str_starts_with($type,'enum:')):?><select name="<?=e($name)?>" required><?php foreach(explode('|',substr($type,5)) as $op):?><option value="<?=e($op)?>"><?=e($op)?></option><?php endforeach?></select>
<?php elseif($type==='comunidad'):?><select name="<?=$name?>" required><?php foreach(COMUNIDADES as $op):?><option><?=e($op)?></option><?php endforeach?></select>
<?php elseif($type==='textarea'):?><textarea name="<?=e($name)?>" required></textarea>
<?php else:?><input name="<?=e($name)?>" type="<?=e($type==='decimal'?'number':$type)?>" <?=$type==='decimal'?'step="0.01"':''?> <?=$type==='number'?'step="1"':''?> required><?php endif?></div><?php endforeach?>
</div><button class="btn">Guardar registro</button></form>
<div class="table-wrap"><h2>Registros recientes (máximo 250)</h2><table><thead><tr><th>ID</th><?php foreach($fields as $f):?><th><?=e($f[1])?></th><?php endforeach?><th>Acción</th></tr></thead><tbody>
<?php foreach($rows as $r):?><tr><td><?=e($r[$pk])?></td><?php foreach($fields as $f):?><td><?=e($r[$f[0]]??'')?></td><?php endforeach?><td><form method="post" class="no-print" onsubmit="return confirm('¿Eliminar este registro?')"><input type="hidden" name="csrf" value="<?=e(csrfToken())?>"><input type="hidden" name="action" value="delete"><input type="hidden" name="id" value="<?=e($r[$pk])?>"><button class="btn danger">Eliminar</button></form></td></tr><?php endforeach?>
</tbody></table></div><?php include __DIR__.'/../../includes/footer.php';?>
