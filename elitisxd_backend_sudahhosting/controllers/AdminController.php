<?php
declare(strict_types=1);

/**
 * ==========================================================
 * ELITISXD BACKEND
 * ----------------------------------------------------------
 * Admin Controller (FINAL)
 * ==========================================================
 */

require_once __DIR__ . '/../helpers/response.php';
require_once __DIR__ . '/../models/BannerModel.php';

class AdminController
{
    private readonly BannerModel $bannerModel;

    public function __construct()
    {
        $this->bannerModel = new BannerModel();
    }

    /**
     * Get all banners.
     *
     * @return void
     */
    public function getBanners(): void
    {
        $this->execute(function () {
            $data = $this->bannerModel->getAll();
            Response::success('Banners retrieved successfully', $data);
        });
    }

    /**
     * Add a new banner.
     *
     * @return void
     */
    public function addBanner(): void
    {
        $this->execute(function () {
            // Read JSON input body
            $input = json_decode(file_get_contents('php://input'), true) ?? [];
            
            $title = $input['title'] ?? null;
            $imageUrl = $input['image_url'] ?? null;
            $redirectUrl = $input['redirect_url'] ?? null;
            $isActive = isset($input['is_active']) ? (bool)$input['is_active'] : true;

            if (empty($title) || empty($imageUrl)) {
                throw new InvalidArgumentException('Title and Image URL are required.');
            }

            $success = $this->bannerModel->create($title, $imageUrl, $redirectUrl, $isActive);
            if ($success) {
                Response::success('Banner added successfully');
            } else {
                Response::error('Failed to add banner', 500);
            }
        });
    }

    /**
     * Delete a banner.
     *
     * @return void
     */
    public function deleteBanner(): void
    {
        $this->execute(function () {
            // Read JSON input body
            $input = json_decode(file_get_contents('php://input'), true) ?? [];
            $bannerId = filter_var($input['banner_id'] ?? null, FILTER_VALIDATE_INT);

            if ($bannerId === false || $bannerId === null || $bannerId <= 0) {
                throw new InvalidArgumentException('Banner ID must be a positive integer.');
            }

            $success = $this->bannerModel->delete($bannerId);
            if ($success) {
                Response::success('Banner deleted successfully');
            } else {
                Response::error('Failed to delete banner or banner not found', 404);
            }
        });
    }

    /**
     * Centralized execution wrapper to handle standard errors.
     *
     * @param callable $callback
     * @return void
     */
    private function execute(callable $callback): void
    {
        try {
            $callback();
        } catch (InvalidArgumentException $e) {
            Response::error($e->getMessage(), 400);
        } catch (RuntimeException $e) {
            Response::error($e->getMessage(), 500);
        } catch (Throwable $e) {
            Response::error($e->getMessage(), 500);
        }
    }
}
