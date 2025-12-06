<?php
include 'conexion.php'; 

$mensaje = "";

if ($_SERVER["REQUEST_METHOD"] == "POST") {
    $cliente = $_POST['cliente_id'];
    $medico = $_POST['medico_id'];
    $servicio = $_POST['servicio_id'];
    $hora_inicio = $_POST['hora_inicio'];

    $consulta = "CALL sp_programar_cita(?, ?, ?, ?, @resultado_mensaje)";

    $stmt = $conexion->prepare($consulta);
    $stmt->bind_param("ssss", $cliente, $medico, $servicio, $hora_inicio); 
    
    if ($stmt->execute()) {
        $obtener_mensaje = $conexion->query("SELECT @resultado_mensaje AS mensaje;");
        $fila = $obtener_mensaje->fetch_assoc();
        $mensaje = $fila['mensaje'];

    } else {
        $mensaje = "ERROR: No se pudo ejecutar el procedimiento almacenado.";
    }
    
    $stmt->close();
}
?>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Agendar Cita - Clínica</title>
</head>
<body>
    <h2>Agendar Nueva Cita</h2>
    
    <?php if (!empty($mensaje)): ?>
        <p style="color: <?= (strpos($mensaje, 'ÉXITO') !== false) ? 'green' : 'red'; ?>;">
            <?= htmlspecialchars($mensaje); ?>
        </p>
    <?php endif; ?>

    <form method="POST" action="index.php">
        <label for="cliente_id">ID Cliente (C001, C002):</label>
        <input type="text" name="cliente_id" required><br><br>

        <label for="medico_id">ID Médico (M001, M002):</label>
        <input type="text" name="medico_id" required><br><br>

        <label for="servicio_id">ID Servicio (S001, S002):</label>
        <input type="text" name="servicio_id" required><br><br>

        <label for="hora_inicio">Fecha y Hora (Ej. 2026-01-15 10:00:00):</label>
        <input type="datetime-local" name="hora_inicio" step="1" required><br><br>

        <button type="submit">Programar Cita</button>
    </form>
</body>
</html>
<?php
$conexion->close();
?>