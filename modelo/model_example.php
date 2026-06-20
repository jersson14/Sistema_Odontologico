<?php
/**
 * Plantilla de conexion para el Sistema Odontologico.
 *
 * Copia este archivo como base para crear tu conexion local y configura las
 * variables de entorno correspondientes. No subas credenciales reales al
 * repositorio.
 */

final class DatabaseExample
{
    private const DEFAULT_HOST = 'localhost';
    private const DEFAULT_DATABASE = 'bd_hc_odontologia';
    private const DEFAULT_USER = 'root';
    private const DEFAULT_PASSWORD = '';
    private const DEFAULT_CHARSET = 'utf8mb4';

    public static function pdo(): PDO
    {
        $host = self::env('DB_HOST', self::DEFAULT_HOST);
        $database = self::env('DB_NAME', self::DEFAULT_DATABASE);
        $user = self::env('DB_USER', self::DEFAULT_USER);
        $password = self::env('DB_PASS', self::DEFAULT_PASSWORD);
        $charset = self::env('DB_CHARSET', self::DEFAULT_CHARSET);

        $dsn = "mysql:host={$host};dbname={$database};charset={$charset}";

        return new PDO($dsn, $user, $password, [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
            PDO::ATTR_EMULATE_PREPARES => false,
        ]);
    }

    public static function mysqli(): mysqli
    {
        $host = self::env('DB_HOST', self::DEFAULT_HOST);
        $database = self::env('DB_NAME', self::DEFAULT_DATABASE);
        $user = self::env('DB_USER', self::DEFAULT_USER);
        $password = self::env('DB_PASS', self::DEFAULT_PASSWORD);
        $charset = self::env('DB_CHARSET', self::DEFAULT_CHARSET);

        $connection = new mysqli($host, $user, $password, $database);

        if ($connection->connect_errno) {
            throw new RuntimeException('Error de conexion MySQL: ' . $connection->connect_error);
        }

        $connection->set_charset($charset);

        return $connection;
    }

    private static function env(string $key, string $default): string
    {
        $value = getenv($key);

        if ($value === false || $value === '') {
            return $default;
        }

        return $value;
    }
}

// Ejemplo de uso con PDO:
// $pdo = DatabaseExample::pdo();
// $stmt = $pdo->query('SELECT NOW() AS fecha_servidor');
// $row = $stmt->fetch();

// Ejemplo de uso con MySQLi:
// $mysqli = DatabaseExample::mysqli();
// $result = $mysqli->query('SELECT NOW() AS fecha_servidor');
