<?php

declare(strict_types=1);

require_once __DIR__ . '/../helpers/jwt_helper.php';
require_once __DIR__ . '/../helpers/response.php';


class AuthMiddleware
{

    /**
     * Check authenticated user
     */
    public static function handle(): array
    {

        $headers = getallheaders();


        if (!isset($headers['Authorization'])) {

            Response::error(
                "Authorization token required",
                401
            );

        }


        $authHeader = $headers['Authorization'];


        if (!str_starts_with($authHeader, 'Bearer ')) {

            Response::error(
                "Invalid authorization format",
                401
            );

        }


        $token = str_replace(
            'Bearer ',
            '',
            $authHeader
        );


        $decoded = JWTHelper::verify($token);

        $_REQUEST['user_id'] = $decoded->data->id;
$_REQUEST['email'] = $decoded->data->email;
$_REQUEST['role'] = $decoded->data->role;


        if (!$decoded) {

            Response::error(
                "Invalid or expired token",
                401
            );

        }


return [
    "user_id" => $decoded->data->id,
    "email" => $decoded->data->email,
    "role" => $decoded->data->role
];

    }

}