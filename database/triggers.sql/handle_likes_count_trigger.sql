create or replace function public.handle_like_count()
returns trigger
language plpgsql
security definer
set search_path=''
as $$
begin
if tg_op= 'insert' then
update public.artworks
set like_count= like_count+1
where id =new.artwork_id;
elsif tg_op= 'delete' then
update public.artworks
set like_count= (like_count-1,0)
where id =old.artwork_id;
end if;
return null;
end;
$$;

create trigger likes_count_trigger 
after insert or delete on public.likes
for each row execute function handle_like_count();