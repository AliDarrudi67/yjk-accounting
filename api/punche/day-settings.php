
<?php

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: http://localhost:4200');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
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

function getBody()
{
    $raw = file_get_contents('php://input');
    $data = json_decode($raw, true);

    return is_array($data) ? $data : [];
}

function validDate($date)
{
    if (
        !is_string($date) ||
        !preg_match('/^\d{4}-\d{2}-\d{2}$/', $date)
    ) {
        return false;
    }

    $parts = explode('-', $date);

    return checkdate(
        (int)$parts[1],
        (int)$parts[2],
        (int)$parts[0]
    );
}

/* =========================
   Authentication
========================= */

$body = getBody();

$token = $_GET['token']
    ?? $_POST['token']
    ?? $body['token']
    ?? null;

if (!$token) {
    response([
        'result' => false,
        'error' => 'توکن ارسال نشده است.',
        'data' => null
    ], 401);
}

$stmt = $pdo->prepare(
    'SELECT id FROM users WHERE token = ? LIMIT 1'
);

$stmt->execute([$token]);

$user = $stmt->fetch(PDO::FETCH_ASSOC);

if (!$user) {
    response([
        'result' => false,
        'error' => 'توکن نامعتبر است.',
        'data' => null
    ], 401);
}

$userId = (int)$user['id'];

/* =========================
   Routing
========================= */

$method = $_SERVER['REQUEST_METHOD'];

try {

    switch ($method) {

        /* =========================
           GET: دریافت تنظیمات روزانه
        ========================= */

        case 'GET':

            $from = $_GET['from'] ?? null;
            $to = $_GET['to'] ?? null;

            if (($from && !validDate($from)) ||
                ($to && !validDate($to))
            ) {

                response([
                    'result' => false,
                    'error' => 'بازه تاریخی معتبر نیست.',
                    'data' => null
                ], 422);
            }

            if (($from && !$to) || (!$from && $to)) {
                response([
                    'result' => false,
                    'error' => 'برای فیلتر تاریخ، هر دو مقدار from و to الزامی هستند.',
                    'data' => null
                ], 422);
            }

            $sql = '
                SELECT
                    attendance_date,
                    late_approved
                FROM attendance_day_settings
                WHERE user_id = ?
            ';

            $params = [$userId];

            if ($from && $to) {
                if ($from > $to) {
                    response([
                        'result' => false,
                        'error' => 'تاریخ شروع نباید بعد از تاریخ پایان باشد.',
                        'data' => null
                    ], 422);
                }

                $sql .= '
                    AND attendance_date BETWEEN ? AND ?
                ';

                $params[] = $from;
                $params[] = $to;
            }

            $sql .= ' ORDER BY attendance_date ASC';

            $stmt = $pdo->prepare($sql);
            $stmt->execute($params);

            $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);

            $data = [];

            foreach ($rows as $row) {
                $data[] = [
                    'attendance_date' => $row['attendance_date'],
                    'late_approved' => (bool)$row['late_approved']
                ];
            }

            response([
                'result' => true,
                'error' => '',
                'data' => $data
            ]);

            break;


        /* =========================
           POST: ثبت یا ویرایش تنظیمات
        ========================= */

        case 'POST':

            $date = $body['attendance_date'] ?? '';
            $approved = $body['late_approved'] ?? null;

            if (!validDate($date)) {
                response([
                    'result' => false,
                    'error' => 'تاریخ واردشده معتبر نیست.',
                    'data' => null
                ], 422);
            }

            if (
                !in_array($approved, [0, 1, '0', '1', true, false], true)
            ) {
                response([
                    'result' => false,
                    'error' => 'وضعیت هماهنگی تأخیر معتبر نیست.',
                    'data' => null
                ], 422);
            }

            $approved = (int)$approved;

            /*
             * اگر برای این روز رکورد وجود داشته باشد،
             * وضعیت آن به‌روزرسانی می‌شود.
             * در غیر این صورت رکورد جدید ساخته می‌شود.
             */

            $stmt = $pdo->prepare(
                'INSERT INTO attendance_day_settings
                    (user_id, attendance_date, late_approved)
                 VALUES (?, ?, ?)
                 ON DUPLICATE KEY UPDATE
                    late_approved = VALUES(late_approved)'
            );

            $stmt->execute([
                $userId,
                $date,
                $approved
            ]);

            response([
                'result' => true,
                'error' => '',
                'data' => [
                    'attendance_date' => $date,
                    'late_approved' => (bool)$approved
                ]
            ]);

            break;


        default:

            response([
                'result' => false,
                'error' => 'متد درخواست پشتیبانی نمی‌شود.',
                'data' => null
            ], 405);
    }
} catch (Throwable $e) {

    error_log('Day Settings API Error: ' . $e->getMessage());

    response([
        'result' => false,
        'error' => 'خطای داخلی سرور رخ داده است.',
        'data' => null
    ], 500);
}
