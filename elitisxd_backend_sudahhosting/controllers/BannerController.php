<?php
declare(strict_types=1);

/**
 * ==========================================================
 * ELITISXD BACKEND
 * ----------------------------------------------------------
 * Banner Controller
 * ==========================================================
 */

require_once __DIR__ . '/../helpers/response.php';
require_once __DIR__ . '/../models/BannerModel.php';

class BannerController
{
    private readonly BannerModel $bannerModel;

    public function __construct()
    {
        $this->bannerModel = new BannerModel();
    }

    public function list(): void
    {
        try {
            $data = $this->bannerModel->getActive();

            Response::success(
                'Banners retrieved successfully',
                $data
            );
        } catch (Throwable $e) {
            Response::error(
                'Failed to retrieve banners',
                500
            );
        }
    }
}