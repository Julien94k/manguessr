-- Schema de la base en ligne au 04/12/2026, jusque-la gere par Hibernate (ddl-auto: update).
-- Une base existante n'execute pas ce fichier : Flyway la marque version 1 (baseline-on-migrate).
-- Ne plus modifier : tout changement passe par un nouveau fichier V<n>__<sujet>.sql.

create table daily_puzzle (
    id bigserial primary key,
    created_at timestamp(6) with time zone not null,
    mode varchar(16) not null,
    puzzle_date date not null,
    theme varchar(8) not null,
    constraint daily_puzzle_mode_check check (mode in ('IMAGES', 'CHARACTERS', 'OPENING', 'ENDING', 'WORDLE', 'COVER_REVEAL')),
    constraint daily_puzzle_theme_check check (theme in ('ANIME', 'MANGA')),
    constraint uk_daily_puzzle unique (puzzle_date, mode, theme)
);

create table media_work (
    id bigserial primary key,
    anilist_id integer not null,
    average_score integer,
    banner_url varchar(512),
    chapters integer,
    country_of_origin varchar(4),
    cover_color varchar(16),
    cover_url varchar(512),
    description text,
    difficulty_tier varchar(8),
    episodes integer,
    favourites integer,
    format varchar(32),
    mal_id integer,
    mangadex_id varchar(36),
    nsfw boolean not null,
    popularity integer,
    source varchar(32),
    status varchar(32),
    title_english varchar(255),
    title_native varchar(255),
    title_romaji varchar(255),
    type varchar(8) not null,
    updated_at timestamp(6) with time zone not null,
    volumes integer,
    release_year integer,
    series_id integer,
    adaptation_popularity integer,
    constraint media_work_difficulty_tier_check check (difficulty_tier in ('EASY', 'MEDIUM', 'HARD')),
    constraint media_work_type_check check (type in ('ANIME', 'MANGA')),
    constraint uk_ijdg0a7gawle7vcc0x69eyhkq unique (anilist_id)
);
create index idx_work_series on media_work (series_id);
create index idx_work_type_popularity on media_work (type, popularity);
create index idx_work_type_tier on media_work (type, difficulty_tier);

create table users (
    id bigserial primary key,
    created_at timestamp(6) without time zone not null,
    email varchar(255) not null,
    password_hash varchar(255) not null,
    role varchar(255) not null,
    username varchar(24) not null,
    constraint uk_6dotkott2kjsp8vw4d0m25fb7 unique (email),
    constraint uk_r43af9ap4edm43mmtq01oddj6 unique (username)
);

create table game_session (
    id bigserial primary key,
    created_at timestamp(6) with time zone not null,
    finished_at timestamp(6) with time zone,
    mode varchar(16) not null,
    play_date date not null,
    status varchar(16) not null,
    theme varchar(8) not null,
    total_score integer not null,
    unlimited boolean not null,
    user_id bigint,
    puzzle_id bigint,
    constraint game_session_mode_check check (mode in ('IMAGES', 'CHARACTERS', 'OPENING', 'ENDING', 'WORDLE', 'COVER_REVEAL')),
    constraint game_session_status_check check (status in ('IN_PROGRESS', 'SOLVED', 'FAILED', 'SKIPPED', 'FINISHED')),
    constraint game_session_theme_check check (theme in ('ANIME', 'MANGA')),
    constraint fk78ltjdyhs8e2rhoa1lb2kfgy9 foreign key (puzzle_id) references daily_puzzle (id),
    constraint fkrjlv4rrhf018tmdwsw38a6i9y foreign key (user_id) references users (id)
);
create index idx_session_mode_date on game_session (mode, play_date);
create index idx_session_user_date on game_session (user_id, play_date);

create table media_character (
    id bigserial primary key,
    anilist_id integer,
    favourites integer,
    image_url varchar(512),
    name varchar(255) not null,
    normalized_name varchar(255) not null,
    work_id bigint not null,
    guest_appearance boolean,
    character_role varchar(16),
    constraint fk34f4f5ju3i3ufngem2j6m17mx foreign key (work_id) references media_work (id)
);
create index idx_character_normalized on media_character (normalized_name);
create index idx_character_work on media_character (work_id);

create table media_credit (
    id bigserial primary key,
    kind varchar(16) not null,
    name varchar(255) not null,
    credit_role varchar(255),
    work_id bigint not null,
    constraint media_credit_kind_check check (kind in ('STUDIO', 'AUTHOR')),
    constraint fkkkf331u73qqqmxfqob453vf4h foreign key (work_id) references media_work (id)
);
create index idx_credit_work on media_credit (work_id);

create table media_image (
    id bigserial primary key,
    kind varchar(16) not null,
    ordinal integer not null,
    url varchar(512) not null,
    volume varchar(16),
    work_id bigint not null,
    constraint fkq069bnevxfcpuhkpofpjf2365 foreign key (work_id) references media_work (id)
);
create index idx_image_work_kind on media_image (work_id, kind);

create table media_tag (
    id bigserial primary key,
    category varchar(64),
    name varchar(128) not null,
    tag_rank integer,
    spoiler boolean not null,
    work_id bigint not null,
    constraint fklnva5wrutpjxcj31mhpw4wbxe foreign key (work_id) references media_work (id)
);
create index idx_tag_work on media_tag (work_id);

create table media_theme (
    id bigserial primary key,
    artist varchar(255),
    audio_url varchar(512),
    kind varchar(4) not null,
    sequence integer not null,
    song_title varchar(255),
    video_url varchar(512),
    work_id bigint not null,
    constraint media_theme_kind_check check (kind in ('OP', 'ED')),
    constraint fkfc35g2tjvoaey9560w9xaqqo5 foreign key (work_id) references media_work (id)
);
create index idx_theme_work_kind on media_theme (work_id, kind);

create table media_title (
    id bigserial primary key,
    kind varchar(16) not null,
    normalized varchar(512) not null,
    title_value varchar(512) not null,
    work_id bigint not null,
    constraint media_title_kind_check check (kind in ('ROMAJI', 'ENGLISH', 'NATIVE', 'SYNONYM')),
    constraint fkck92d2gwfehrdq541mo0h2jan foreign key (work_id) references media_work (id)
);
create index idx_title_normalized on media_title (normalized);
create index idx_title_work on media_title (work_id);

create table media_work_genre (
    work_id bigint not null,
    genre varchar(64),
    constraint fkmhbw4r32c1yjp22bs01kwptx5 foreign key (work_id) references media_work (id)
);

create table puzzle_round (
    id bigserial primary key,
    difficulty varchar(8) not null,
    ordinal integer not null,
    payload text,
    puzzle_id bigint not null,
    work_id bigint not null,
    constraint puzzle_round_difficulty_check check (difficulty in ('EASY', 'MEDIUM', 'HARD')),
    constraint fkphm14m04xag6xkinby2akl00o foreign key (puzzle_id) references daily_puzzle (id),
    constraint fkr7m8ue6vimga3b70euw5j2yqm foreign key (work_id) references media_work (id)
);
create index idx_puzzle_round_puzzle on puzzle_round (puzzle_id);

create table media_character_alt_name (
    character_id bigint not null,
    alt_name varchar(255),
    constraint fkke8m93tkfu5fnolb80d0nt6p4 foreign key (character_id) references media_character (id)
);

create table session_round (
    id bigserial primary key,
    attempts_used integer not null,
    clues_unlocked integer not null,
    difficulty varchar(8) not null,
    ordinal integer not null,
    payload text,
    score integer not null,
    status varchar(16) not null,
    session_id bigint not null,
    work_id bigint not null,
    constraint session_round_difficulty_check check (difficulty in ('EASY', 'MEDIUM', 'HARD')),
    constraint session_round_status_check check (status in ('IN_PROGRESS', 'SOLVED', 'FAILED', 'SKIPPED', 'FINISHED')),
    constraint fk9owyfjldldhvwgn9hjardw7bm foreign key (work_id) references media_work (id),
    constraint fkq70hp4hcb63iwuqbp74khja7l foreign key (session_id) references game_session (id)
);
create index idx_round_session on session_round (session_id);

create table round_attempt (
    id bigserial primary key,
    attempt_number integer not null,
    correct boolean not null,
    created_at timestamp(6) with time zone not null,
    raw_answer varchar(512),
    guessed_work_id bigint,
    round_id bigint not null,
    constraint fkb2emgx8lmqrvu4db1lmge8qpg foreign key (guessed_work_id) references media_work (id),
    constraint fkoivq1p0fqrtc193ph26mfyll7 foreign key (round_id) references session_round (id)
);
create index idx_attempt_round on round_attempt (round_id);
