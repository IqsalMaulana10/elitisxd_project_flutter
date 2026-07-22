<?php

require_once __DIR__ . '/../middleware/AuthMiddleware.php';


$user = AuthMiddleware::handle();


echo json_encode([
    "success"=>true,
    "user"=>$user
]);