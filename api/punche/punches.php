
<?php

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: http://localhost:4200');
header('Access-Control-Allow-Methods: GET, POST, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');
header('Access-Control-Allow-Credentials: true');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

include '../core/db.php';

global $pdo;

/* =========================
   Helpers
========================= */

function response($data, $status = 200)
{
    http_response_code($status);

    echo json_encode(
        $data,
        JSON_UNESCAPED_UNICODE
    );

    exit;
}

function body()
{
    $raw = file_get_contents('php://input');
    $data = json_decode($raw, true);

    return is_array($data) ? $data : [];
}

function validDate($date)
{
    if (!is_string($date) || !preg_match('/^\d{4}-\d{2}-\d{2}$/', $date)) {
        return false;
    }

    $parts = explode('-', $date);

    return checkdate(
        (int)$parts[1],
        (int)$parts[2],
        (int)$parts[0]
    );
}

function normalizeTime($time)
{
    if (!is_string($time)) {
        return false;
    }

    if (!preg_match('/^([01]\d|2[0-3]):([0-5]\d)(:([0-5]\d))?$/', $time)) {
        return false;
    }

    return strlen($time) === 5 ? $time . ':00' : $time;
}

/* =========================
   Authentication
========================= */

$token = $_GET['token'] ?? ($_POST['token'] ?? null);

if (!$token) {
    response(['error' => 'توکن ارسال نشده است.'], 401);
}

$stmt = $pdo->prepare(
    'SELECT id FROM users WHERE token = ? LIMIT 1'
);

$stmt->execute([$token]);

$user = $stmt->fetch(PDO::FETCH_ASSOC);

if (!$user) {
    response(['error' => 'توکن نامعتبر است.'], 401);
}

$userId = (int)$user['id'];

/* =========================
   Routing
========================= */

$action = $_GET['action'] ?? '';
$method = $_SERVER['REQUEST_METHOD'];

try {

    switch ($action) {

        /* =========================
           LIST
        ========================= */

        case 'list':

            if ($method !== 'GET') {
                response(['error' => 'Method not allowed'], 405);
            }

            $stmt = $pdo->prepare(
                'SELECT
                    id,
                    user_id,
                    punch_date,
                    punch_time
                 FROM punches
                 WHERE user_id = ?
                 ORDER BY
                    punch_date ASC,
                    punch_time ASC,
                    id ASC'
            );

            $stmt->execute([$userId]);

            response($stmt->fetchAll(PDO::FETCH_ASSOC));

            break;


        /* =========================
           ADD
        ========================= */

        case 'add':

            if ($method !== 'POST') {
                response(['error' => 'Method not allowed'], 405);
            }

            $b = body();

            $date = $b['punch_date'] ?? '';
            $time = $b['punch_time'] ?? '';

            $normalizedTime = normalizeTime($time);

            if (!validDate($date) || $normalizedTime === false) {
                response([
                    'error' => 'تاریخ یا ساعت واردشده معتبر نیست.'
                ], 422);
            }

            /*
             * ثبت تردد تکراری مجاز است.
             * محدودیت یکتا در دیتابیس نیز باید حذف شده باشد.
             */

            $stmt = $pdo->prepare(
                'INSERT INTO punches
                    (user_id, punch_date, punch_time)
                 VALUES (?, ?, ?)'
            );

            $stmt->execute([
                $userId,
                $date,
                $normalizedTime
            ]);

            $id = (int)$pdo->lastInsertId();

            $stmt = $pdo->prepare(
                'SELECT
                    id,
                    user_id,
                    punch_date,
                    punch_time
                 FROM punches
                 WHERE id = ? AND user_id = ?
                 LIMIT 1'
            );

            $stmt->execute([$id, $userId]);

            response($stmt->fetch(PDO::FETCH_ASSOC), 201);

            break;


        /* =========================
           EDIT
        ========================= */

        case 'edit':

            if ($method !== 'POST') {
                response(['error' => 'Method not allowed'], 405);
            }

            $b = body();

            $id = isset($b['id']) ? (int)$b['id'] : 0;
            $time = $b['punch_time'] ?? '';

            $normalizedTime = normalizeTime($time);

            if ($id <= 0 || $normalizedTime === false) {
                response([
                    'error' => 'شناسه یا ساعت واردشده معتبر نیست.'
                ], 422);
            }

            // فقط تردد متعلق به کاربر قابل ویرایش است.
            $stmt = $pdo->prepare(
                'UPDATE punches
                 SET punch_time = ?
                 WHERE id = ? AND user_id = ?'
            );

            $stmt->execute([
                $normalizedTime,
                $id,
                $userId
            ]);

            // rowCount ممکن است در صورت ثابت بودن مقدار صفر باشد.
            $stmt = $pdo->prepare(
                'SELECT
                    id,
                    user_id,
                    punch_date,
                    punch_time
                 FROM punches
                 WHERE id = ? AND user_id = ?
                 LIMIT 1'
            );

            $stmt->execute([$id, $userId]);

            $punch = $stmt->fetch(PDO::FETCH_ASSOC);

            if (!$punch) {
                response(['error' => 'تردد موردنظر پیدا نشد.'], 404);
            }

            response($punch);

            break;


        /* =========================
           DELETE
        ========================= */

        case 'delete':

            if ($method !== 'GET' && $method !== 'DELETE') {
                response(['error' => 'Method not allowed'], 405);
            }

            $id = isset($_GET['id']) ? (int)$_GET['id'] : 0;

            if ($id <= 0) {
                response(['error' => 'شناسه تردد معتبر نیست.'], 422);
            }

            $stmt = $pdo->prepare(
                'DELETE FROM punches
                 WHERE id = ? AND user_id = ?'
            );

            $stmt->execute([$id, $userId]);

            if ($stmt->rowCount() === 0) {
                response(['error' => 'تردد موردنظر پیدا نشد.'], 404);
            }

            response([
                'ok' => true,
                'deleted' => $stmt->rowCount()
            ]);

            break;


        /* =========================
           UNKNOWN ACTION
        ========================= */

        default:

            response(['error' => 'عملیات نامعتبر است.'], 404);
    }
} catch (Throwable $e) {

    error_log('Punch API Error: ' . $e->getMessage());

    response([
        'error' => 'خطای داخلی سرور رخ داده است.'
    ], 500);
}
