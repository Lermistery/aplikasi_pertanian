<?php

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

// Handle preflight request browser
if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    http_response_code(200);
    exit;
}

// ... lanjut kode include config.php dll ...

// Header wajib biar Flutter tau ini JSON
header('Content-Type: application/json; charset=utf-8');

// Matikan error reporting HTML biar gak ngerusak JSON saat error
error_reporting(0);

// Koneksi
include 'config.php';

// Cek method request (Wajib POST)
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    echo json_encode(["status" => "error", "message" => "Metode request harus POST"]);
    exit;
}

// 1. Ambil data dari Form Data Flutter (Biar cocok sama code Flutter yang tadi)
$login = isset($_POST['login']) ? $_POST['login'] : '';
$password = isset($_POST['password']) ? $_POST['password'] : '';

// Validasi input gak boleh kosong
if(empty($login) || empty($password)){
    echo json_encode(["status" => "error", "message" => "Username dan Password wajib diisi"]);
    exit;
}

// 2. Pengamanan Anti Hack (SQL Injection) -> WAJIB
$login = $conn->real_escape_string($login);
$password = $conn->real_escape_string($password);

// 3. Query Cek User
// Kita cari user berdasarkan email ATAU username
$sql = "SELECT * FROM users WHERE (username='$login' OR email='$login') AND password='$password'";
$result = $conn->query($sql);

if($result->num_rows > 0){
    $userData = $result->fetch_assoc();
    echo json_encode([
        "status" => "success", 
        "message" => "Login berhasil",
        "user" => [
            "id" => $userData['id'], 
            "username" => $userData['username'],
            "level" => $userData['level'], // Tambah ini
            "xp" => $userData['xp']        // Tambah ini
        ]
    ]);
} else {
    echo json_encode([
        "status" => "fail", 
        "message" => "Username/email atau password salah"
    ]);
}

$conn->close();
?>
