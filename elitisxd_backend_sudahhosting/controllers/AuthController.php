<?php

declare(strict_types=1);


require_once __DIR__ . '/../services/AuthService.php';
require_once __DIR__ . '/../helpers/response.php';


class AuthController
{

    private AuthService $authService;



    public function __construct()
    {
        $this->authService = new AuthService();
    }




    /**
     * Register
     *
     * POST /auth/register
     */
    public function register(): void
    {

        try {


            $data = json_decode(
                file_get_contents("php://input"),
                true
            );


            if (!is_array($data)) {

                Response::error(
                    "Invalid request body",
                    400
                );

                return;
            }



            $result = $this->authService
                ->register($data);



    Response::success(
    "Register successful",
    $result,
    201
);



        } catch (Exception $e) {


            Response::error(
                $e->getMessage(),
                400
            );


        }

    }






    /**
     * Login
     *
     * POST /auth/login
     */
    public function login(): void
    {

        try {


            $data = json_decode(
                file_get_contents("php://input"),
                true
            );


            if (!is_array($data)) {


                Response::error(
                    "Invalid request body",
                    400
                );


                return;

            }



            $result = $this->authService
                ->login($data);



Response::success(
    "Login successful",
    $result
);



        } catch (Exception $e) {


            Response::error(
                $e->getMessage(),
                401
            );


        }

    }







    /**
     * Get current profile
     *
     * GET /profile
     *
     * JWT middleware nanti
     */
    public function profile(): void
    {

        try {


            // sementara testing
            // nanti diganti dari JWT middleware

            $userId = $_GET['user_id'] ?? null;



            if (!$userId) {

                Response::error(
                    "User ID required",
                    400
                );

                return;

            }



            $result = $this->authService
                ->profile(
                    (int)$userId
                );



            Response::success(
                "Profile retrieved successfully",
                $result
            );



        } catch(Exception $e) {


            Response::error(
                $e->getMessage(),
                404
            );


        }

    }


}