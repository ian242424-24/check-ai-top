-- check ai top 리뷰 테이블
-- Supabase 대시보드 > SQL Editor 에 통째로 붙여넣고 Run 하세요. 여러 번 실행해도 됩니다.

create table if not exists public.reviews (
  id          bigint generated always as identity primary key,
  user_id     uuid not null default auth.uid() references auth.users (id) on delete cascade,
  target      text not null check (target in ('site','chatgpt','gemini','claude','deepseek','grok','copilot','perplexity')),
  stars       int  not null check (stars between 1 and 5),
  nickname    text check (char_length(nickname) <= 20),
  body        text check (char_length(body) <= 500),
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  unique (user_id, target)          -- 한 사람(브라우저)당 대상별 리뷰 1개
);

alter table public.reviews enable row level security;

-- 누구나 읽기
drop policy if exists "reviews are public" on public.reviews;
create policy "reviews are public" on public.reviews
  for select using (true);

-- 로그인(익명 로그인 포함)한 사람은 자기 리뷰만 쓰기/고치기/지우기
drop policy if exists "insert own review" on public.reviews;
create policy "insert own review" on public.reviews
  for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists "update own review" on public.reviews;
create policy "update own review" on public.reviews
  for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists "delete own review" on public.reviews;
create policy "delete own review" on public.reviews
  for delete to authenticated using (auth.uid() = user_id);

-- 부적절한 리뷰는 대시보드 Table Editor 에서 직접 지우면 됩니다.
