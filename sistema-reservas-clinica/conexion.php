<?php

$host = "localhost";
$usuario = "Carl-00;
$contrasena = "";
$base_datos = "ReservaBasico";


$conexion = new mysqli($host, $usuario, $contrasena, $base_datos);

if ($conexion->connect_error) {
    die("Error de conexión a la base de datos: " . $conexion->connect_error);
}

$conexion->set_charset("utf8");

?>