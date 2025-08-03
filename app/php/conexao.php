<?php
$env = parse_ini_file('.env');
$host = $env['DB_HOST'];
$port = $env['DB_PORT'];
$dbname = $env['DB_DATABASE'];
$user = $env['DB_USERNAME'];
$password = $env['DB_PASSWORD'];

$dsn = "mysql:host=$host;port=$port;dbname=$dbname;charset=utf8mb4";

try {
    $pdo = new PDO($dsn, $user, $password);

    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

    $sql_create_table = "
    CREATE TABLE IF NOT EXISTS calculos_imc (
        id INT AUTO_INCREMENT PRIMARY KEY,
        peso DECIMAL(5, 2) NOT NULL,
        altura DECIMAL(3, 2) NOT NULL,
        imc DECIMAL(5, 2) NOT NULL,
        classificacao VARCHAR(50) NOT NULL,
        data_calculo TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    );";
    
    $pdo->exec($sql_create_table);

} catch (PDOException $e) {
    die("Erro de banco de dados: " . $e->getMessage());
}
?>
