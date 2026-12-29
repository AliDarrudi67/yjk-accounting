import { Component, computed, DestroyRef, inject, signal } from '@angular/core';
import { RouterModule } from '@angular/router';
import { catchError, map, of } from 'rxjs';

import { ApiEndpoints } from '../../core/config/apiEndpoints';
import { MainService } from '../../core/services/main.service';

import {
  calculateLateDeficit,
  calculateLateMinutes,
  calculateTotalDeficit,
  calculateWorkDeficit,
  clock,
  dayNet,
  dur,
  fa,
  jalaliYM,
  nowHM,
  requiredWorkMinutes,
  toMin,
  ymd,
} from '../../core/utils/attendance.utils';

/** پاسخ خام اندپوینت */
interface PunchDto {
  id: number;
  user_id: number;
  punch_date: string;
  punch_time: string;
}

/** ساختار داخلی تردد */
export interface Punch {
  id: number;
  date: string;
  time: string;
}

/** تردد موقت برای ثبت دستی */
interface ManualPunch {
  id: number;
  time: string;
}

@Component({
  selector: 'app-dashboard',
  standalone: true,
  imports: [RouterModule],
  templateUrl: './dashboard.component.html',
  styleUrl: './dashboard.component.scss',
})
export class DashboardComponent {
  private mainService = inject(MainService);

  readonly fa = fa;
  readonly dur = dur;
  readonly Math = Math;
  now = signal(new Date());

  punches = signal<Punch[]>([]);

  loading = signal(false);
  error = signal<string | null>(null);

  editingId = signal<number | null>(null);
  editTime = signal('');

  /** وضعیت هماهنگی تأخیر هر روز با منابع انسانی */
  dayApprovals = signal<Record<string, boolean>>({});

  /** ترددهای موقت برای ثبت دستی */
  manualPunches = signal<ManualPunch[]>([]);

  private manualId = -1;

  constructor() {
    const timer = setInterval(() => {
      this.now.set(new Date());
    }, 30_000);

    inject(DestroyRef).onDestroy(() => clearInterval(timer));

    this.load();
  }

  /* =========================
     دریافت ترددها
  ========================= */

  load() {
    this.loading.set(true);
    this.error.set(null);

    this.mainService
      .get(ApiEndpoints.punche.list)
      .pipe(
        map((rows: PunchDto[]) =>
          (rows ?? []).map((r) => ({
            id: Number(r.id),
            date: r.punch_date,
            time: r.punch_time.slice(0, 5),
          })),
        ),
        catchError((e) => {
          this.error.set('خطا در دریافت ترددها');
          console.error(e);
          return of([] as Punch[]);
        }),
      )
      .subscribe((rows) => {
        this.punches.set(rows);
        this.loading.set(false);
      });
  }

  /* =========================
     اطلاعات زمان
  ========================= */

  today = computed(() => ymd(this.now()));

  nowMin = computed(() => toMin(nowHM(this.now())));

  todayDate = computed(() =>
    new Intl.DateTimeFormat('fa-IR', {
      dateStyle: 'full',
    }).format(this.now()),
  );

  /* =========================
     ترددهای امروز
  ========================= */

  todayPunches = computed(() =>
    this.punches()
      .filter((p) => p.date === this.today())
      .sort((a, b) => a.time.localeCompare(b.time) || a.id - b.id),
  );

  times = computed(() => this.todayPunches().map((p) => p.time));

  isInside = computed(() => this.times().length % 2 === 1);

  netToday = computed(() => dayNet(this.times(), this.nowMin()));

  /* =========================
     محاسبه تأخیر
  ========================= */

  lateMinutes = computed(() => {
    const firstEntry = this.times()[0];

    return calculateLateMinutes(firstEntry);
  });

  /**
   * null یعنی هنوز وضعیت هماهنگی مشخص نشده.
   * true یعنی با منابع انسانی هماهنگ شده.
   * false یعنی هماهنگ نشده.
   */
  lateApproval = computed<boolean | null>(() => {
    const date = this.today();
    const approvals = this.dayApprovals();

    return Object.prototype.hasOwnProperty.call(approvals, date)
      ? approvals[date]
      : null;
  });

  lateApproved = computed(() => this.lateApproval() === true);

  lateStatusAnswered = computed(() => this.lateApproval() !== null);

  setLateApproval(approved: boolean) {
    this.dayApprovals.update((current) => ({
      ...current,
      [this.today()]: approved,
    }));
  }

  changeLateApproval() {
    this.dayApprovals.update((current) => {
      const updated = { ...current };
      delete updated[this.today()];
      return updated;
    });
  }

  /* =========================
     ساعت کاری موردنیاز
  ========================= */

  requiredToday = computed(() =>
    requiredWorkMinutes(this.lateMinutes(), this.lateApproved()),
  );

  /** کسری ساعت کاری عادی */
  workDeficit = computed(() => calculateWorkDeficit(this.netToday()));

  /** کسری ناشی از تأخیر تأییدنشده */
  lateDeficit = computed(() =>
    this.lateApproved()
      ? 0
      : calculateLateDeficit(this.netToday(), this.lateMinutes(), false),
  );

  /** مجموع کسری */
  totalDeficit = computed(() =>
    calculateTotalDeficit(
      this.netToday(),
      this.lateMinutes(),
      this.lateApproved(),
    ),
  );

  /* =========================
     ردیف‌های ورود و خروج
  ========================= */

  rows = computed(() => {
    const list = this.todayPunches();

    return list.map((p, index) => {
      const isIn = index % 2 === 0;
      const next = list[index + 1];

      let gap: number | null = null;
      let live = false;

      if (!isIn) {
        if (next) {
          gap = toMin(next.time) - toMin(p.time);
        } else {
          gap = this.nowMin() - toMin(p.time);
          live = true;
        }
      }

      return {
        ...p,
        isIn,
        gap,
        live,
      };
    });
  });

  /* =========================
     زمان خروج پیشنهادی
  ========================= */

  exitInfo = computed(() => {
    const remaining = this.requiredToday() - this.netToday();

    if (remaining <= 0) {
      return {
        label: 'ساعت کاری امروز کامل شده',
        time: '',
        done: true,
      };
    }

    if (this.times().length === 0) {
      return {
        label: 'اگر همین الان وارد شوی',
        time: clock(this.nowMin() + remaining),
        done: false,
      };
    }

    if (this.isInside()) {
      return {
        label: 'ساعت خروج',
        time: clock(this.nowMin() + remaining),
        done: false,
      };
    }

    return {
      label: 'اگر همین الان وارد شوی',
      time: clock(this.nowMin() + remaining),
      done: false,
    };
  });

  /* =========================
     تراز ماهانه
  ========================= */

  monthBalance = computed(() => {
    const currentMonth = jalaliYM(this.today());

    const byDate = new Map<string, Punch[]>();

    const sortedPunches = [...this.punches()].sort(
      (a, b) =>
        a.date.localeCompare(b.date) ||
        a.time.localeCompare(b.time) ||
        a.id - b.id,
    );

    for (const punch of sortedPunches) {
      if (jalaliYM(punch.date) !== currentMonth) {
        continue;
      }

      const current = byDate.get(punch.date) ?? [];
      current.push(punch);
      byDate.set(punch.date, current);
    }

    let balance = 0;

    byDate.forEach((dayPunches, date) => {
      const times = dayPunches.map((p) => p.time);

      const live = date === this.today() ? this.nowMin() : undefined;

      const net = dayNet(times, live);

      const late = calculateLateMinutes(times[0]);

      const approved = this.dayApprovals()[date] === true;

      const required = requiredWorkMinutes(late, approved);

      balance += net - required;
    });

    return {
      balance,
      days: byDate.size,
    };
  });

  /* =========================
     ثبت تردد فعلی
  ========================= */

  register() {
    const body = {
      punch_date: this.today(),
      punch_time: nowHM() + ':00',
    };

    this.mainService.post(ApiEndpoints.punche.add, body).subscribe({
      next: (r) => {
        this.punches.update((list) => [
          ...list,
          {
            id: Number(r.id),
            date: r.punch_date,
            time: r.punch_time.slice(0, 5),
          },
        ]);
      },
      error: (e) => {
        console.error(e);
        this.error.set('ثبت تردد انجام نشد');
      },
    });
  }

  /* =========================
     ویرایش تردد
  ========================= */

  startEdit(punch: Punch) {
    this.editingId.set(punch.id);
    this.editTime.set(punch.time);
  }

  saveEdit() {
    const id = this.editingId();
    const time = this.editTime();

    if (id === null || !time) {
      return;
    }

    this.mainService
      .post(ApiEndpoints.punche.edit, {
        id,
        punch_time: time + ':00',
      })
      .subscribe({
        next: (r) => {
          this.punches.update((list) =>
            list.map((p) =>
              p.id === id
                ? {
                    id: Number(r.id),
                    date: r.punch_date,
                    time: r.punch_time.slice(0, 5),
                  }
                : p,
            ),
          );

          this.editingId.set(null);
        },
        error: (e) => {
          console.error(e);
          this.error.set('ویرایش تردد انجام نشد');
        },
      });
  }

  cancelEdit() {
    this.editingId.set(null);
    this.editTime.set('');
  }

  /* =========================
     حذف تردد
  ========================= */

  remove(id: number) {
    if (!confirm('این تردد حذف شود؟')) {
      return;
    }

    this.mainService.delete(ApiEndpoints.punche.delete, id).subscribe({
      next: () => {
        this.punches.update((list) => list.filter((p) => p.id !== id));
      },
      error: (e) => {
        console.error(e);
        this.error.set('حذف تردد انجام نشد');
      },
    });
  }

  /* =========================
     ثبت دستی ترددها
  ========================= */

  addManualPunch() {
    this.manualPunches.update((list) => [
      ...list,
      {
        id: this.manualId--,
        time: '',
      },
    ]);
  }

  updateManualPunch(id: number, time: string) {
    this.manualPunches.update((list) =>
      list.map((item) => (item.id === id ? { ...item, time } : item)),
    );
  }

  removeManualPunch(id: number) {
    this.manualPunches.update((list) => list.filter((item) => item.id !== id));
  }

  submitManualPunches() {
    const items = this.manualPunches().filter((item) =>
      /^\d{2}:\d{2}$/.test(item.time),
    );

    if (items.length === 0) {
      this.error.set('حداقل یک ساعت معتبر وارد کنید');
      return;
    }

    const requests = items.map((item) =>
      this.mainService.post(ApiEndpoints.punche.add, {
        punch_date: this.today(),
        punch_time: item.time + ':00',
      }),
    );

    // ثبت مستقل هر تردد؛ در صورت خطا، بقیه درخواست‌ها متوقف نمی‌شوند.
    let completed = 0;
    let failed = false;

    requests.forEach((request) => {
      request.subscribe({
        next: (r) => {
          this.punches.update((list) => [
            ...list,
            {
              id: Number(r.id),
              date: r.punch_date,
              time: r.punch_time.slice(0, 5),
            },
          ]);

          completed++;

          if (completed === requests.length && !failed) {
            this.manualPunches.set([]);
            this.error.set(null);
          }
        },
        error: (e) => {
          failed = true;
          console.error(e);
          this.error.set('ثبت بعضی از ترددهای دستی انجام نشد');
        },
      });
    });
  }
}
