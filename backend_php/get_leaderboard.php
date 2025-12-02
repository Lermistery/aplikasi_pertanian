<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");

include 'config.php';

// Ambil Top 50 User, urutkan Level Gede -> Kecil, terus XP Gede -> Kecil
$sql = "SELECT username, level, xp FROM users ORDER BY level DESC, xp DESC LIMIT 50";
$result = $conn->query($sql);

$leaderboard = array();
while($row = $result->fetch_assoc()) {
    $leaderboard[] = $row;
}

echo json_encode($leaderboard);
$conn->close();
?>
