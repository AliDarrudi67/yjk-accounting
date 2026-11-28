import { HttpClient } from '@angular/common/http';
import { Component, computed, DestroyRef, inject, signal } from '@angular/core';
import { RouterModule } from '@angular/router';
import { catchError, map, of } from 'rxjs';
import { ApiEndpoints } from '../../core/config/apiEndpoints';
import { MainService } from '../../core/services/main.service';
import {
  clock,
  dayNet,
  dur,
  fa,
  jalaliYM,
  nowHM,
  STD_MINUTES,
  toMin,
  ymd,
} from '../../core/utils/attendance.utils';

/** شکل خام پاسخ اندپوینت */
interface PunchDto {
  id: number;
  user_id: number;
  punch_date: string; // YYYY-MM-DD
  punch_time: string; // HH:mm:ss
}

/** شکل نرمال‌شده داخلی (همان Punch قبلی) */
export interface Punch {
  id: number;
  date: string; // YYYY-MM-DD
  time: string; // HH:mm
}

@Component({
  selector: 'app-dashboard',
  standalone: true,
  imports: [RouterModule],
  templateUrl: './dashboard.component.html',
  styleUrl: './dashboard.component.scss',
})
export class DashboardComponent {
  private http = inject(HttpClient);

  readonly fa = fa;
  readonly dur = dur;

  now = signal(new Date());
  editingId = signal<number | null>(null);
  editTime = signal('');

  /** لیست ترددها از سرور */
  punches = signal<Punch[]>([]);
  loading = signal(false);
  error = signal<string | null>(null);

  constructor(private mainService: MainService) {
    const t = setInterval(() => this.now.set(new Date()), 30_000);
    inject(DestroyRef).onDestroy(() => clearInterval(t));

    this.load();
  }

  /** دریافت داده از اندپوینت */
  load() {
    this.loading.set(true);
    this.error.set(null);
    this.mainService
      .get(ApiEndpoints.punche.list)
      .pipe(
        map((rows) =>
          rows.map((r: any) => ({
            id: r.id,
            date: r.punch_date,
            time: r.punch_time.slice(0, 5), // HH:mm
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

  today = computed(() => ymd(this.now()));
  nowMin = computed(() => toMin(nowHM(this.now())));

  todayDate = computed(() =>
    new Intl.DateTimeFormat('fa-IR', { dateStyle: 'full' }).format(this.now()),
  );

  todayPunches = computed(() =>
    this.punches()
      .filter((p) => p.date === this.today())
      .sort((a, b) => a.time.localeCompare(b.time)),
  );

  /** ردیف‌ها: زوج‌ها ورود، فردها خروج؛ برای هر خروج فاصله تا ورود بعدی */
  rows = computed(() => {
    const list = this.todayPunches();
    return list.map((p, i) => {
      const isIn = i % 2 === 0;
      const next = list[i + 1];
      let gap: number | null = null;
      let live = false;
      if (!isIn) {
        if (next) gap = toMin(next.time) - toMin(p.time);
        else {
          gap = this.nowMin() - toMin(p.time);
          live = true;
        }
      }
      return { ...p, isIn, gap, live };
    });
  });

  times = computed(() => this.todayPunches().map((p) => p.time));
  isInside = computed(() => this.times().length % 2 === 1);

  netToday = computed(() => dayNet(this.times(), this.nowMin()));

  exitInfo = computed(() => {
    const t = this.times();
    const remaining = STD_MINUTES - this.netToday();
    if (t.length === 0) {
      return {
        label: 'اگر همین الان وارد شوی',
        time: clock(this.nowMin() + STD_MINUTES),
        done: false,
      };
    }
    if (this.isInside()) {
      if (remaining <= 0)
        return { label: 'ساعت کاری امروز کامل شده', time: '', done: true };
      return {
        label: 'ساعت خروج',
        time: clock(this.nowMin() + remaining),
        done: false,
      };
    }
    if (remaining <= 0)
      return { label: 'ساعت کاری امروز کامل شده', time: '', done: true };
    return {
      label: 'اگر همین الان وارد شوی',
      time: clock(this.nowMin() + remaining),
      done: false,
    };
  });

  monthBalance = computed(() => {
    const ym = jalaliYM(this.today());
    const byDate = new Map<string, string[]>();
    for (const p of [...this.punches()].sort((a, b) =>
      a.time.localeCompare(b.time),
    )) {
      if (jalaliYM(p.date) !== ym) continue;
      byDate.set(p.date, [...(byDate.get(p.date) ?? []), p.time]);
    }
    let balance = 0;
    byDate.forEach((times, date) => {
      const live = date === this.today() ? this.nowMin() : undefined;
      balance += dayNet(times, live) - STD_MINUTES;
    });
    return { balance, days: byDate.size };
  });

  // ------- عملیات نوشتن: به اندپوینت وصل کن -------

  register() {
    const body = {
      punch_date: this.today(),
      punch_time: nowHM() + ':00',
    };
    this.mainService.post(ApiEndpoints.punche.add, body).subscribe({
      next: (r) =>
        this.punches.update((list) => [
          ...list,
          { id: r.id, date: r.punch_date, time: r.punch_time.slice(0, 5) },
        ]),
      error: (e) => console.error(e),
    });
  }

  startEdit(p: Punch) {
    this.editingId.set(p.id);
    this.editTime.set(p.time);
  }

  saveEdit() {
    const id = this.editingId();
    const time = this.editTime();
    if (id === null || !time) return;
    this.mainService
      .post(ApiEndpoints.punche.edit, { id, punch_time: time + ':00' })
      .subscribe({
        next: (r) =>
          this.punches.update((list) =>
            list.map((p) =>
              p.id === id
                ? {
                    id: r.id,
                    date: r.punch_date,
                    time: r.punch_time.slice(0, 5),
                  }
                : p,
            ),
          ),
        error: (e) => console.error(e),
      });
    this.editingId.set(null);
  }

  cancelEdit() {
    this.editingId.set(null);
  }

  remove(id: number) {
    if (!confirm('این تردد حذف شود؟')) return;
    this.mainService.delete(ApiEndpoints.punche.delete, id).subscribe({
      next: () =>
        this.punches.update((list) => list.filter((p) => p.id !== id)),
      error: (e) => console.error(e),
    });
  }
}
