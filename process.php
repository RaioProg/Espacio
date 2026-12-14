<?php

require_once 'conexion.php';

function login($nick, $contrasena) {
    $nick = trim($_POST['nick'] ?? ''); 
    $contrasena = trim($_POST['contrasena'] ?? '');

    if($nick === '' || $contrasena === '') {
        return 'Por favor, complete todos los campos.';
    }elseif ($_POST['accion'] === 'login'){

    }
}

function register($new_username, $new_password) {
    $new_username = trim($_POST['new_username'] ?? ''); 
    $new_password = trim($_POST['new_password'] ?? '');

    if($new_username === '' || $new_password === '') {
        return 'Por favor, complete todos los campos.';
    }elseif ($_POST['accion'] === 'register'){
        $_SESSION['new_username'][$new_username] = password_hash($new_password, PASSWORD_DEFAULT);
        echo 'Registro exitoso. Ahora puede iniciar sesión.';
    }
}
