<?php

declare(strict_types=1);

require_once __DIR__ . '/../helpers/jwt_helper.php';
require_once __DIR__ . '/../models/UserModel.php';
require_once __DIR__ . '/../helpers/validator.php';


class AuthService
{
    private UserModel $userModel;


    public function __construct()
    {
        $this->userModel = new UserModel();
    }



    /**
     * Register new user
     */
    public function register(
        array $data
    ): array {


        $name = trim($data['name'] ?? '');
        
        $username = trim($data['username'] ?? '');
        
        $email = trim($data['email'] ?? '');
        
        $password = $data['password'] ?? '';



        // Validate required field

        if (
            empty($name) ||
            empty($username) ||
            empty($email) ||
            empty($password)
        ) {

            throw new Exception(
                "Name, email and password are required"
            );

        }



        // Validate email

        if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {

            throw new Exception(
                "Invalid email format"
            );

        }



        // Check existing email

        if ($this->userModel->existsEmail($email)) {

            throw new Exception(
                "Email already registered"
            );

        }



        // Hash password

        $hashedPassword = password_hash(
            $password,
            PASSWORD_DEFAULT
        );



        // Create user

        $userId = $this->userModel->create(
            $name,
            $username,
            $email,
            $hashedPassword
        );



        $user = $this->userModel->findById($userId);



        return [
            "user" => $user
        ];

    }





    /**
     * Login user
     */
    public function login(
        array $data
    ): array {


        $email = trim($data['email'] ?? '');

        $password = $data['password'] ?? '';



        if (
            empty($email) ||
            empty($password)
        ) {

            throw new Exception(
                "Email and password are required"
            );

        }



        // Find user

        $user = $this->userModel
            ->findByEmail($email);



        if ($user === null) {

            throw new Exception(
                "Invalid email or password"
            );

        }



        // Verify password

        if (
            !password_verify(
                $password,
                $user['password']
            )
        ) {

            throw new Exception(
                "Invalid email or password"
            );

        }



        // Remove password from response

        unset($user['password']);



        return [
            "user" => $user,
            "token" => JWTHelper::generate($user)
        ];

    }




    /**
     * Get profile
     */
    public function profile(
        int $userId
    ): array {


        $user = $this->userModel
            ->findById($userId);



        if ($user === null) {

            throw new Exception(
                "User not found"
            );

        }



        return $user;

    }
}