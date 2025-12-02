<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");

include 'config.php';

// Pastikan method POST
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    echo json_encode(["status" => "error", "message" => "Method not allowed"]);
    exit;
}

// Ambil data dari Flutter
$username = $_POST['username'] ?? '';
$email    = $_POST['email'] ?? '';
$password = $_POST['password'] ?? '';

// Validasi input
if (empty($username) || empty($email) || empty($password)) {
    echo json_encode(["status" => "error", "message" => "Semua kolom wajib diisi!"]);
    exit;
}

// Escape string biar aman (Anti SQL Injection)
$username = $conn->real_escape_string($username);
$email    = $conn->real_escape_string($email);
$password = $conn->real_escape_string($password);

// Cek apakah Username atau Email sudah ada?
$cek = $conn->query("SELECT id FROM users WHERE username='$username' OR email='$email'");

if ($cek->num_rows > 0) {
    echo json_encode(["status" => "error", "message" => "Username atau Email sudah terdaftar!"]);
} else {
    // Simpan data baru
    // Catatan: Untuk production, password HARUS di-hash (password_hash). 
    // Tapi biar sinkron sama login.php yg kamu punya skrg, kita simpan plain text dulu.
    $sql = "INSERT INTO users (username, email, password) VALUES ('$username', '$email', '$password')";
    
    if ($conn->query($sql) === TRUE) {
        echo json_encode(["status" => "success", "message" => "Registrasi Berhasil! Silakan Login."]);
    } else {
        echo json_encode(["status" => "error", "message" => "Gagal menyimpan data: " . $conn->error]);
    }
}

$conn->close();
?>
