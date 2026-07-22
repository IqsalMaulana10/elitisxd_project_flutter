<?php

header('Content-Type: application/json');

$host = 'api.themoviedb.org';

$resolvedIp = gethostbyname($host);

$ch = curl_init('https://api.themoviedb.org/3/movie/popular');

curl_setopt_array($ch, [
    CURLOPT_RETURNTRANSFER => true,
    CURLOPT_TIMEOUT => 15,
]);

$response = curl_exec($ch);

$result = [
    'host' => $host,
    'resolved_ip' => $resolvedIp,
    'curl_errno' => curl_errno($ch),
    'curl_error' => curl_error($ch),
    'http_code' => curl_getinfo($ch, CURLINFO_HTTP_CODE),
];

curl_close($ch);

echo json_encode($result, JSON_PRETTY_PRINT);