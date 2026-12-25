<?php

$files = glob(dirname(__DIR__) . '/var/cache/prod/*.preload.php');
if (false === $files) {
    return;
}

foreach ($files as $file) {
    // Symfony создаёт эти файлы при прогреве кеша prod.
    /** @psalm-suppress UnresolvableInclude */
    require $file;
}
