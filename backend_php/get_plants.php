<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
include 'config.php';

$user_id = $_POST['user_id'];

$sql = "SELECT * FROM plants WHERE user_id = '$user_id' ORDER BY date DESC";
$result = $conn->query($sql);

$plants = array();
while($row = $result->fetch_assoc()) {
    $plants[] = $row;
}

echo json_encode($plants);
$conn->close();
?>
