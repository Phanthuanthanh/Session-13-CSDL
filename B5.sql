use b1;

delimiter $$

create trigger trg_before_insert_users
before insert on users
for each row
begin
    if new.email not like '%@%.%' then
        signal sqlstate '45000'
        set message_text = 'email không hợp lệ';
    end if;

    if new.username not regexp '^[a-zA-Z0-9_]+$' then
        signal sqlstate '45000'
        set message_text = 'username chỉ được chứa chữ cái, số và dấu gạch dưới';
    end if;
end$$

delimiter ;

delimiter $$

create procedure add_user(
    in p_username varchar(50),
    in p_email varchar(100),
    in p_created_at date
)
begin
    insert into users (username, email, created_at)
    values (p_username, p_email, p_created_at);
end$$

delimiter ;
call add_user('valid_user_1', 'valid1@email.com', '2025-02-01');
call add_user('invalid-user!', 'test@email.com', '2025-02-01');
call add_user('invalidemail', 'invalidemail', '2025-02-01');
select * from users;
