<?php
declare(strict_types=1);

/**
 * ==========================================================
 * ELITISXD BACKEND
 * ----------------------------------------------------------
 * core/Router.php (Refactored)
 * ==========================================================
 */

require_once __DIR__ . '/../helpers/response.php';

class Router
{
    /**
     * Registered routes table.
     * Format: [$path][$method] => [
     *     'controller'  => ControllerName,
     *     'action'      => ActionName,
     *     'middlewares' => [MiddlewareClasses...]
     * ]
     *
     * @var array
     */
    private array $routes = [];

    /**
     * Dependency container for controllers.
     *
     * @var array
     */
    private array $container = [];

    /**
     * Current path prefix for route grouping.
     *
     * @var string
     */
    private string $currentGroupPrefix = '';

    /**
     * Current middlewares to apply to route grouping.
     *
     * @var array
     */
    private array $currentGroupMiddlewares = [];

    /**
     * Path of last registered route (for chaining middleware).
     *
     * @var string|null
     */
    private ?string $lastRegisteredPath = null;

    /**
     * HTTP method of last registered route (for chaining middleware).
     *
     * @var string|null
     */
    private ?string $lastRegisteredMethod = null;

    /**
     * Router constructor.
     *
     * @param array $container
     */
    public function __construct(array $container = [])
    {
        $this->container = $container;
    }

    /*
    |--------------------------------------------------------------------------
    | Route Registration Methods
    |--------------------------------------------------------------------------
    */

    /**
     * Register a GET route.
     *
     * @param string $path
     * @param array $handler [ControllerClass, MethodName]
     * @return self
     */
    public function get(string $path, array $handler): self
    {
        $this->addRoute('GET', $path, $handler);
        return $this;
    }

    /**
     * Register a POST route.
     *
     * @param string $path
     * @param array $handler [ControllerClass, MethodName]
     * @return self
     */
    public function post(string $path, array $handler): self
    {
        $this->addRoute('POST', $path, $handler);
        return $this;
    }

    /**
     * Register a PUT route.
     *
     * @param string $path
     * @param array $handler [ControllerClass, MethodName]
     * @return self
     */
    public function put(string $path, array $handler): self
    {
        $this->addRoute('PUT', $path, $handler);
        return $this;
    }

    /**
     * Register a DELETE route.
     *
     * @param string $path
     * @param array $handler [ControllerClass, MethodName]
     * @return self
     */
    public function delete(string $path, array $handler): self
    {
        $this->addRoute('DELETE', $path, $handler);
        return $this;
    }

    /**
     * Define a group of routes sharing a prefix and optional middlewares.
     *
     * @param string $prefix
     * @param callable $callback
     * @param array $middlewares
     * @return void
     */
    public function group(string $prefix, callable $callback, array $middlewares = []): void
    {
        $previousPrefix = $this->currentGroupPrefix;
        $previousMiddlewares = $this->currentGroupMiddlewares;

        $this->currentGroupPrefix = $previousPrefix . '/' . trim($prefix, '/');
        $this->currentGroupMiddlewares = array_merge($previousMiddlewares, $middlewares);

        $callback($this);

        $this->currentGroupPrefix = $previousPrefix;
        $this->currentGroupMiddlewares = $previousMiddlewares;
    }

    /**
     * Attach middleware to the last registered route or the current group.
     *
     * @param string $middlewareClass
     * @return self
     */
    public function middleware(string $middlewareClass): self
    {
        if ($this->lastRegisteredPath !== null && $this->lastRegisteredMethod !== null) {
            $path = $this->lastRegisteredPath;
            $method = $this->lastRegisteredMethod;
            $this->routes[$path][$method]['middlewares'][] = $middlewareClass;
        } else {
            $this->currentGroupMiddlewares[] = $middlewareClass;
        }
        return $this;
    }

    /**
     * Internal helper to record a route mapping.
     *
     * @param string $method
     * @param string $path
     * @param array $handler [ControllerClass, MethodName]
     * @return void
     */
    private function addRoute(string $method, string $path, array $handler): void
    {
        $fullPath = $this->currentGroupPrefix . '/' . trim($path, '/');
        $normalizedPath = '/' . trim($fullPath, '/');
        $upperMethod = strtoupper($method);

        $this->routes[$normalizedPath][$upperMethod] = [
            'controller'  => $handler[0],
            'action'      => $handler[1],
            'middlewares' => $this->currentGroupMiddlewares,
        ];

        $this->lastRegisteredPath = $normalizedPath;
        $this->lastRegisteredMethod = $upperMethod;
    }

    /*
    |--------------------------------------------------------------------------
    | Dispatch Logic
    |--------------------------------------------------------------------------
    */

    /**
     * Dispatch the current request to mapped controller action.
     * Handles parsing, error pages, and global exceptions.
     *
     * @return void
     */
    public function run(): void
    {
        try {
            $requestMethod = $_SERVER['REQUEST_METHOD'] ?? 'GET';
            $requestUri = $_SERVER['REQUEST_URI'] ?? '/';
            $scriptName = $_SERVER['SCRIPT_NAME'] ?? '';

            // Resolve path relative to application root (stripping local subdirs and /api prefix dynamically)
            $basePath = rtrim(dirname($scriptName), '/\\');
            $parsedUrl = parse_url($requestUri);
            $path = $parsedUrl['path'] ?? '';

            if ($basePath !== '' && str_starts_with($path, $basePath)) {
                $path = substr($path, strlen($basePath));
            }

            $normalizedPath = '/' . trim($path, '/');

            // 1. Check if the path exists in routing table (under any HTTP method)
            if (!isset($this->routes[$normalizedPath])) {
                Response::error("Route '{$normalizedPath}' not found.", 404);
            }

            // 2. Check if the HTTP method is allowed for this path
            $upperMethod = strtoupper($requestMethod);
            if (!isset($this->routes[$normalizedPath][$upperMethod])) {
                $allowedMethods = array_keys($this->routes[$normalizedPath]);
                header('Allow: ' . implode(', ', $allowedMethods));
                Response::error("Method '{$requestMethod}' not allowed for path '{$normalizedPath}'. Allowed methods: " . implode(', ', $allowedMethods), 405);
            }

            // 3. Resolve controller and action metadata
            $route = $this->routes[$normalizedPath][$upperMethod];
            $controllerName = $route['controller'];
            $actionName = $route['action'];
            $middlewares = $route['middlewares'] ?? [];

            // Execute Middlewares
            foreach ($middlewares as $middleware) {

                $instance = new $middleware();

                $instance->handle();

            }

            // 4. Resolve controller from container or instantiate dynamically
            $controllerInstance = null;
            if (isset($this->container[$controllerName])) {
                $controllerInstance = $this->container[$controllerName]();
            } else {
                if (!class_exists($controllerName)) {
                    Response::error("Controller Class '{$controllerName}' not found.", 404);
                }
                $controllerInstance = new $controllerName();
            }

            if ($controllerInstance === null) {
                Response::error("Failed to instantiate controller '{$controllerName}'.", 404);
            }

            // 5. Check if action method exists on controller
            if (!method_exists($controllerInstance, $actionName)) {
                Response::error("Action method '{$actionName}' not found in controller '{$controllerName}'.", 404);
            }

            // 6. Invoke the action
            $controllerInstance->$actionName();

        } catch (\Throwable $e) {
            // Global Exception Handler
            Response::error('Global Exception: ' . $e->getMessage(), 500);
        }
    }
}
