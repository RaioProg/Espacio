<?php
session_start();
header('Content-Type: application/json');
require_once 'conexion.php';

if (($_POST['accion'] ?? '') === 'register') {
    register(
        $pdo,
        trim($_POST['nick'] ?? ''),
        $_POST['contrasena'] ?? '',
        trim($_POST['email'] ?? '')
    );
}
if(($_POST['accion'] ?? '') === 'login'){
    login(
        $pdo,
        trim($_POST['email'] ?? ''),
        $_POST['contrasena'] ?? '',
    );
}

function login(PDO $pdo, string $email, string $contrasena): void {
    if ($email === '' || $contrasena === '') {
        echo json_encode(['ok' => false, 'error' => 'Por favor, complete todos los campos.']);
        return;
    }

    try {
        $stmt = $pdo->prepare('CALL Login(?)');
        $stmt->execute([$email]);
        $filas = $stmt->fetchAll(PDO::FETCH_ASSOC);
        $stmt->closeCursor();

        $fila = $filas[0] ?? null;

        if ($fila && password_verify($contrasena, $fila['contrasena'])) {
            session_regenerate_id(true);
            $_SESSION['mail'] = $fila['mail'];
            echo json_encode(['ok' => true]);
        } else {
            echo json_encode(['ok' => false, 'error' => 'Usuario o contraseña incorrectos']);
        }
    }  catch (PDOException $e) {
    error_log($e->getMessage());
    http_response_code(500);
    echo json_encode(['ok' => false, 'error' => $e->getMessage()]);
}}

function register(PDO $pdo, string $nick, string $contrasena, string $email): void {
    if ($nick === '' || $contrasena === '' || $email === '') {
        echo json_encode(['ok' => false, 'error' => 'Por favor, complete todos los campos.']);
        return;
    }

    try {
        $hash = password_hash($contrasena, PASSWORD_DEFAULT);

        $stmt = $pdo->prepare("CALL Registro(?, ?, ?, @eror)");
        $stmt->execute([$nick, $email, $hash]);
        $stmt->closeCursor();

        $res = $pdo->query('SELECT @eror AS eror')->fetch(PDO::FETCH_ASSOC);
        $codigo = isset($res['eror']) ? (int)$res['eror'] : -999;

        switch ($codigo) {
            case 0:
                session_regenerate_id(true);
                echo json_encode(['ok' => true]);
                break;
            case 1:
                echo json_encode(['ok' => false, 'error' => 'Complete el campo del nombre de usuario']);
                break;
            case 2:
                echo json_encode(['ok' => false, 'error' => 'Ese nombre de usuario ya existe']);
                break;
            default:
                echo json_encode(['ok' => false, 'error' => 'No se pudo completar el registro']);
        }
    } catch (PDOException $e) {
        error_log($e->getMessage());
        http_response_code(500);
        echo json_encode(['ok' => false, 'error' => 'Error del servidor']);
    }
}

