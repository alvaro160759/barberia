<?php

return [
    'paths' => ['api/*', 'sanctum/csrf-cookie'],
    'allowed_methods' => ['*'],
    'allowed_origins' => array_filter(array_merge(
        ['http://localhost:5173', 'http://localhost:3031', 'http://127.0.0.1:5173', 'http://127.0.0.1:3031'],
        array_map('trim', explode(',', (string) env('FRONTEND_URL', '')))
    )),
    'allowed_origins_patterns' => ['/https?:\/\/.*\.ngrok-free\.dev/', '/https?:\/\/localhost(:[0-9]+)?/'],
    'allowed_headers' => ['*'],
    'exposed_headers' => [],
    'max_age' => 0,
    'supports_credentials' => true,
];
