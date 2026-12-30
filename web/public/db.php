<?php
declare(strict_types=1);

function lumusot_db(): PDO
{
    static $pdo = null;
    if ($pdo instanceof PDO) {
        return $pdo;
    }

    $host = getenv('MYSQL_HOST') ?: 'mariadb';
    $port = getenv('MYSQL_PORT') ?: '3306';
    $db   = getenv('MYSQL_DATABASE') ?: 'lumusot';
    $user = getenv('MYSQL_USER') ?: 'lumusot_user';
    $pass = getenv('MYSQL_PASSWORD') ?: 'lumusot_pass_dev';

    $dsn = "mysql:host={$host};port={$port};dbname={$db};charset=utf8mb4";
    $pdo = new PDO($dsn, $user, $pass, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    ]);
    return $pdo;
}

function lumusot_server_online(): bool
{
    $host = getenv('GAME_HOST') ?: 'lumusot-server';
    $port = (int)(getenv('GAME_LOGIN_PORT') ?: 7171);
    $fp = @fsockopen($host, $port, $errno, $errstr, 1.0);
    if ($fp) {
        fclose($fp);
        return true;
    }
    return false;
}
