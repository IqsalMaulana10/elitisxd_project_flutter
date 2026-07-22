<?php
declare(strict_types=1);

/**
 * ==========================================================
 * ELITISXD BACKEND
 * ----------------------------------------------------------
 * Validation Helper
 * ==========================================================
 */

class Validator
{
    private array $data;
    private array $errors = [];
    private bool $nullable = false;

    public function __construct(array $data)
    {
        $this->data = $this->sanitize($data);
    }

    /*
    |--------------------------------------------------------------------------
    | Sanitize Input
    |--------------------------------------------------------------------------
    */

    private function sanitize(array $data): array
    {
        foreach ($data as $key => $value) {

            if (is_string($value)) {

                $data[$key] = trim($value);

            }

        }

        return $data;
    }

    /*
    |--------------------------------------------------------------------------
    | Nullable
    |--------------------------------------------------------------------------
    */

    public function nullable(): self
    {
        $this->nullable = true;
        return $this;
    }

    /*
    |--------------------------------------------------------------------------
    | Required
    |--------------------------------------------------------------------------
    */

    public function required(string $field): self
    {
        if (
            !isset($this->data[$field]) ||
            $this->data[$field] === ''
        ) {
            $this->errors[$field] = "{$field} is required.";
        }

        return $this;
    }

    /*
    |--------------------------------------------------------------------------
    | Email
    |--------------------------------------------------------------------------
    */

    public function email(string $field): self
    {
        if ($this->skip($field)) return $this;

        if (!filter_var($this->data[$field], FILTER_VALIDATE_EMAIL)) {

            $this->errors[$field] = "{$field} is not a valid email.";

        }

        return $this;
    }

    /*
    |--------------------------------------------------------------------------
    | URL
    |--------------------------------------------------------------------------
    */

    public function url(string $field): self
    {
        if ($this->skip($field)) return $this;

        if (!filter_var($this->data[$field], FILTER_VALIDATE_URL)) {

            $this->errors[$field] = "{$field} is not a valid URL.";

        }

        return $this;
    }

    /*
    |--------------------------------------------------------------------------
    | Minimum Length
    |--------------------------------------------------------------------------
    */

    public function min(string $field, int $length): self
    {
        if ($this->skip($field)) return $this;

        if (mb_strlen($this->data[$field]) < $length) {

            $this->errors[$field] =
                "{$field} must be at least {$length} characters.";

        }

        return $this;
    }

    /*
    |--------------------------------------------------------------------------
    | Maximum Length
    |--------------------------------------------------------------------------
    */

    public function max(string $field, int $length): self
    {
        if ($this->skip($field)) return $this;

        if (mb_strlen($this->data[$field]) > $length) {

            $this->errors[$field] =
                "{$field} may not exceed {$length} characters.";

        }

        return $this;
    }

    /*
    |--------------------------------------------------------------------------
    | Numeric
    |--------------------------------------------------------------------------
    */

    public function numeric(string $field): self
    {
        if ($this->skip($field)) return $this;

        if (!is_numeric($this->data[$field])) {

            $this->errors[$field] =
                "{$field} must be numeric.";

        }

        return $this;
    }

    /*
    |--------------------------------------------------------------------------
    | Integer
    |--------------------------------------------------------------------------
    */

    public function integer(string $field): self
    {
        if ($this->skip($field)) return $this;

        if (
            filter_var(
                $this->data[$field],
                FILTER_VALIDATE_INT
            ) === false
        ) {

            $this->errors[$field] =
                "{$field} must be an integer.";

        }

        return $this;
    }

    /*
    |--------------------------------------------------------------------------
    | Between
    |--------------------------------------------------------------------------
    */

    public function between(
        string $field,
        int|float $min,
        int|float $max
    ): self {

        if ($this->skip($field)) return $this;

        if (
            $this->data[$field] < $min ||
            $this->data[$field] > $max
        ) {

            $this->errors[$field] =
                "{$field} must be between {$min} and {$max}.";

        }

        return $this;
    }

    /*
    |--------------------------------------------------------------------------
    | Same
    |--------------------------------------------------------------------------
    */

    public function same(
        string $field,
        string $other
    ): self {

        if ($this->skip($field)) return $this;

        if (
            !isset($this->data[$other]) ||
            $this->data[$field] !== $this->data[$other]
        ) {

            $this->errors[$field] =
                "{$field} must match {$other}.";

        }

        return $this;
    }

    /*
    |--------------------------------------------------------------------------
    | In Array
    |--------------------------------------------------------------------------
    */

    public function in(
        string $field,
        array $allowed
    ): self {

        if ($this->skip($field)) return $this;

        if (
            !in_array(
                $this->data[$field],
                $allowed,
                true
            )
        ) {

            $this->errors[$field] =
                "{$field} contains an invalid value.";

        }

        return $this;
    }

    /*
    |--------------------------------------------------------------------------
    | Regex
    |--------------------------------------------------------------------------
    */

    public function regex(
        string $field,
        string $pattern
    ): self {

        if ($this->skip($field)) return $this;

        if (!preg_match($pattern, $this->data[$field])) {

            $this->errors[$field] =
                "{$field} format is invalid.";

        }

        return $this;
    }

    /*
    |--------------------------------------------------------------------------
    | Skip Nullable
    |--------------------------------------------------------------------------
    */

    private function skip(string $field): bool
    {
        if (
            $this->nullable &&
            (
                !isset($this->data[$field]) ||
                $this->data[$field] === ''
            )
        ) {

            $this->nullable = false;
            return true;

        }

        return !isset($this->data[$field]);
    }

    /*
    |--------------------------------------------------------------------------
    | Validation Result
    |--------------------------------------------------------------------------
    */

    public function passes(): bool
    {
        return empty($this->errors);
    }

    public function fails(): bool
    {
        return !$this->passes();
    }

    /*
    |--------------------------------------------------------------------------
    | Errors
    |--------------------------------------------------------------------------
    */

    public function errors(): array
    {
        return $this->errors;
    }

    /*
    |--------------------------------------------------------------------------
    | Data
    |--------------------------------------------------------------------------
    */

    public function data(): array
    {
        return $this->data;
    }

    /*
    |--------------------------------------------------------------------------
    | First Error
    |--------------------------------------------------------------------------
    */

    public function first(): ?string
    {
        return empty($this->errors)
            ? null
            : reset($this->errors);
    }
}