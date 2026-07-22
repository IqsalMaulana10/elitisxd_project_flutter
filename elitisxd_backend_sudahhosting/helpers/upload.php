<?php
declare(strict_types=1);

/**
 * ==========================================================
 * ELITISXD BACKEND
 * ----------------------------------------------------------
 * Upload Helper
 * ==========================================================
 */

require_once __DIR__ . '/../config/constants.php';
require_once __DIR__ . '/response.php';

class Upload
{
    /**
     * Upload Image
     *
     * @param string $field
     * @param string $destination
     * @return string
     */
    public static function image(
        string $field,
        string $destination
    ): string {

        if (!isset($_FILES[$field])) {

            Response::error(
                "{$field} is required.",
                422
            );

        }

        $file = $_FILES[$field];

        if ($file['error'] !== UPLOAD_ERR_OK) {

            Response::error(
                "Failed to upload image.",
                400
            );

        }

        if ($file['size'] > MAX_UPLOAD_SIZE) {

            Response::error(
                "Maximum upload size is 5 MB.",
                400
            );

        }

        $extension = strtolower(
            pathinfo(
                $file['name'],
                PATHINFO_EXTENSION
            )
        );

        if (
            !in_array(
                $extension,
                ALLOWED_IMAGE_EXTENSIONS,
                true
            )
        ) {

            Response::error(
                "Invalid image format.",
                400
            );

        }

        if (!is_dir($destination)) {

            mkdir(
                $destination,
                0777,
                true
            );

        }

        $filename =
            uniqid('img_', true) .
            '.' .
            $extension;

        $target =
            rtrim($destination, '/') .
            '/' .
            $filename;

        if (
            !move_uploaded_file(
                $file['tmp_name'],
                $target
            )
        ) {

            Response::error(
                "Failed to save image.",
                500
            );

        }

        return $filename;
    }

    /**
     * Delete Image
     */
    public static function delete(
        string $path
    ): bool {

        if (
            file_exists($path)
        ) {

            return unlink($path);

        }

        return false;
    }

    /**
     * Check Image Exists
     */
    public static function exists(
        string $path
    ): bool {

        return file_exists($path);

    }

    /**
     * Generate Image URL
     */
    public static function url(
        string $folder,
        string $filename
    ): string {

        return BASE_URL .
            '/uploads/' .
            trim($folder, '/') .
            '/' .
            $filename;

    }
}