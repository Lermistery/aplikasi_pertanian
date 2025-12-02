<?php

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
include 'config.php';

$user_id  = $_POST['user_id'];
$name     = $_POST['name'];
$location = $_POST['location'];
$notes    = $_POST['notes'];
// Ambil jam, kalau kosong default 07:00 pagi
$reminder = !empty($_POST['reminder_time']) ? $_POST['reminder_time'] : '07:00'; 

$sql = "INSERT INTO plants (user_id, name, location, date, notes, reminder_time) VALUES ('$user_id', '$name', '$location', NOW(), '$notes', '$reminder')";

if ($conn->query($sql) === TRUE) {
    echo json_encode(["status" => "success"]);
} else {
    echo json_encode(["status" => "error", "message" => $conn->error]);
}
$conn->close();
?>

