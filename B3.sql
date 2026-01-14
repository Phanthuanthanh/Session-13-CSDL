use b1;

delimiter $$

create trigger trg_before_insert_like
before insert on likes
for each row
begin
    declare post_owner int;

    -- lấy user_id của bài đăng
    select user_id
    into post_owner
    from posts
    where post_id = new.post_id;

    -- nếu người like chính là chủ bài viết thì báo lỗi
    if post_owner = new.user_id then
        signal sqlstate '45000'
        set message_text = 'không được like bài đăng của chính mình';
    end if;
end$$

delimiter ;

delimiter $$

create trigger trg_after_insert_like
after insert on likes
for each row
begin
    update posts
    set like_count = like_count + 1
    where post_id = new.post_id;
end$$

delimiter ;

delimiter $$

create trigger trg_after_delete_like
after delete on likes
for each row
begin
    update posts
    set like_count = like_count - 1
    where post_id = old.post_id;
end$$

delimiter ;

delimiter $$

create trigger trg_after_update_like
after update on likes
for each row
begin
    if old.post_id <> new.post_id then
        update posts
        set like_count = like_count - 1
        where post_id = old.post_id;

        update posts
        set like_count = like_count + 1
        where post_id = new.post_id;
    end if;
end$$

delimiter ;

insert into likes (user_id, post_id)
values (1, 1);

insert into likes (user_id, post_id)
values (2, 1);
select post_id, like_count from posts where post_id = 1;

update likes
set post_id = 3
where user_id = 2 and post_id = 1;
select post_id, like_count from posts where post_id in (1, 3);

delete from likes
where user_id = 2 and post_id = 3;
select post_id, like_count from posts where post_id = 3;

select * from posts;
select * from user_statistics;
