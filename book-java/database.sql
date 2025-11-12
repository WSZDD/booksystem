-- database.sql
-- 删除书时 同时删除book表和book_detail表信息 触发器
CREATE OR REPLACE FUNCTION DELETE_BOOK_DETAIL_FUNC() RETURNS TRIGGER AS
$$
DECLARE
BEGIN
    DELETE FROM book_detail WHERE book_id = OLD.book_id;
    RETURN OLD;
END
$$ LANGUAGE PLPGSQL;

CREATE TRIGGER delete_book_trigger
    BEFORE DELETE
    ON book
    FOR EACH ROW
EXECUTE PROCEDURE DELETE_BOOK_DETAIL_FUNC();


--页码 页信息数量 %书名% %作者名% 模糊查询 limit函数 存储过程 book表
CREATE OR REPLACE FUNCTION SELECT_BOOK_FUNC(
    IN page INTEGER, --从1开始的页码
    IN maxPage INTEGER, --每页含有的数据数量
    IN bookName VARCHAR, --书名
    IN bookAuthor VARCHAR, --作者
    OUT book_id INTEGER,
    OUT book_name VARCHAR,
    OUT book_author VARCHAR,
    OUT isbn VARCHAR,
    OUT stock INTEGER
)
RETURNS SETOF record
AS
$$
DECLARE
    deviation INTEGER;
    result    record;
BEGIN
    deviation := (page - 1) * maxPage;
    
    FOR result IN
        SELECT *
        FROM book
        WHERE book.book_name LIKE '%' || bookName || '%'
          AND book.book_author LIKE '%' || bookAuthor || '%'
        -- 1. [必需] 增加 ORDER BY 确保分页顺序稳定
        ORDER BY 
            book.book_id
        -- 2. [修正] 修正 LIMIT 语法
        --    错误: LIMIT deviation, maxPage
        --    正确: LIMIT <count> OFFSET <offset>
        LIMIT 
            maxPage 
        OFFSET 
            deviation 
    LOOP 
        book_id     := result.book_id;
        book_name   := result.book_name;
        book_author := result.book_author;
        isbn        := result.isbn;
        stock       := result.stock;
        RETURN NEXT;
    END LOOP;
END;
$$ LANGUAGE PLPGSQL;

--使用该函数的例子
SELECT *
FROM SELECT_BOOK_FUNC(2, 2, '1', '1');

--借书前判断库存是否>=1 函数 返回值bool true-库存有 false-库存无
CREATE OR REPLACE FUNCTION SELECT_STOCK_FUNC(IN bookID INTEGER)
RETURNS BOOLEAN -- 使用 RETURNS 代替 OUT
AS
$$
DECLARE
    totalStock INTEGER;
BEGIN
    SELECT stock
    INTO totalStock
    FROM book
    WHERE book_id = bookID;

    -- COALESCE(totalStock, 0) > 0 会直接返回 TRUE 或 FALSE
    RETURN COALESCE(totalStock, 0) > 0;
END;
$$ LANGUAGE PLPGSQL;

SELECT *
FROM SELECT_STOCK_FUNC(1); --使用该函数的例子

--删除借书信息时 使书的库存加一 触发器
CREATE OR REPLACE FUNCTION ADD_BOOK_STOCK_FUNC() RETURNS TRIGGER AS
$$
DECLARE
BEGIN
    UPDATE book SET stock=stock+1 WHERE book_id=OLD.book_id;
    RETURN OLD;
END
$$ LANGUAGE PLPGSQL;

CREATE TRIGGER delete_borrow_info_trigger
    AFTER DELETE ON borrow_info
    FOR EACH ROW
EXECUTE PROCEDURE ADD_BOOK_STOCK_FUNC();
