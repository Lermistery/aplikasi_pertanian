<?php
$host = "localhost"; // biasanya localhost
$user = "root";      // user MySQL
$pass = "";          // password MySQL
$db   = "pertanian_db";

$conn = new mysqli($host, $user, $pass, $db);
if ($conn->connect_error) {
    die(json_encode(["status" => "error", "message" => "DB connection failed"]));
}
?>
