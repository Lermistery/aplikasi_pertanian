<?php
// --- HEADER CORS WAJIB BUAT FLUTTER WEB ---
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

// Handle Request "Basa-basi" Browser (Preflight Request)
if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    http_response_code(200);
    exit();
}

header("Content-Type: application/json; charset=UTF-8");

include 'config.php';

// Cek koneksi dulu
if ($conn->connect_error) {
    die(json_encode(["status" => "error", "message" => "Connection failed: " . $conn->connect_error]));
}

// Ambil data
$user_id = isset($_POST['user_id']) ? $_POST['user_id'] : '';
$level   = isset($_POST['level']) ? $_POST['level'] : '';
$xp      = isset($_POST['xp']) ? $_POST['xp'] : '';

if(empty($user_id)) {
    echo json_encode(["status" => "error", "message" => "User ID kosong"]);
    exit();
}

// Update DB
$sql = "UPDATE users SET level = '$level', xp = '$xp' WHERE id = '$user_id'";

if ($conn->query($sql) === TRUE) {
    echo json_encode(["status" => "success"]);
} else {
    // Kirim pesan error SQL kalau gagal
    echo json_encode(["status" => "error", "message" => $conn->error]);
}

$conn->close();
?>
