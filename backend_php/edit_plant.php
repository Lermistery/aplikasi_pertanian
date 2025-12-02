<?php

header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");
include 'config.php';

$id       = $_POST['id'];
$name     = $_POST['name'];
$location = $_POST['location'];
$notes    = $_POST['notes'];
$reminder = $_POST['reminder_time']; // Ambil jam baru

$sql = "UPDATE plants SET name='$name', location='$location', notes='$notes', reminder_time='$reminder' WHERE id='$id'";

if ($conn->query($sql) === TRUE) {
    echo json_encode(["status" => "success"]);
} else {
    echo json_encode(["status" => "error", "message" => $conn->error]);
}
$conn->close();
?>
