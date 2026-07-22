<?php

declare(strict_types=1);

require_once __DIR__ . '/../helpers/response.php';

class ApiController
{
    public function index(): void
    {
        Response::success(
            'Welcome to Elitisxd REST API',
            [
                'status' => 'online',
                'version' => '1.0.0',
                'developer' => 'Iqsal Maulana Firmansyah',
                'documentation' => '/api/movie/popular'
            ]
        );
    }
}