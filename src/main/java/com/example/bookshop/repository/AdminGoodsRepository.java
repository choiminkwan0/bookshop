package com.example.bookshop.repository;

import com.example.bookshop.dto.*;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.BeanPropertyRowMapper;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.jdbc.support.KeyHolder;
import org.springframework.stereotype.Repository;

import org.springframework.jdbc.core.PreparedStatementSetter;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.util.List;
import java.util.Map;
import java.util.ArrayList;

@Repository
@RequiredArgsConstructor
public class AdminGoodsRepository {

    private final JdbcTemplate jdbcTemplate;

    // 1. 상품 등록
    public int insertNewGoods(Map<String, Object> newGoodsMap) {
        // 시퀀스 번호 미리 조회
        String sqlId = "SELECT seq_goods_id.nextval FROM dual";
        int goods_id = jdbcTemplate.queryForObject(sqlId, Integer.class);

        String sql = "INSERT INTO t_shopping_goods (goods_id, goods_sort, goods_title, goods_writer, " +
                     "goods_publisher, goods_price, goods_sales_price, goods_point, goods_published_date, " +
                     "goods_total_page, goods_isbn, goods_delivery_price, goods_delivery_date, goods_status, " +
                     "goods_writer_intro, goods_intro, goods_publisher_comment, goods_recommendation, " +
                     "goods_contents_order) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";

        jdbcTemplate.update(sql, ps -> {
            ps.setInt(1, goods_id);
            ps.setString(2, (String) newGoodsMap.get("goods_sort"));
            ps.setString(3, (String) newGoodsMap.get("goods_title"));
            ps.setString(4, (String) newGoodsMap.get("goods_writer"));
            ps.setString(5, (String) newGoodsMap.get("goods_publisher"));
            ps.setInt(6, Integer.parseInt(newGoodsMap.get("goods_price").toString()));
            ps.setInt(7, Integer.parseInt(newGoodsMap.get("goods_sales_price").toString()));
            ps.setInt(8, Integer.parseInt(newGoodsMap.get("goods_point").toString()));
            ps.setString(9, (String) newGoodsMap.get("goods_published_date"));
            ps.setInt(10, Integer.parseInt(newGoodsMap.get("goods_total_page").toString()));
            ps.setString(11, (String) newGoodsMap.get("goods_isbn"));
            ps.setInt(12, Integer.parseInt(newGoodsMap.get("goods_delivery_price").toString()));
            ps.setString(13, (String) newGoodsMap.get("goods_delivery_date"));
            ps.setString(14, (String) newGoodsMap.get("goods_status"));
            ps.setString(15, (String) newGoodsMap.get("goods_writer_intro"));
            ps.setString(16, (String) newGoodsMap.get("goods_intro"));
            ps.setString(17, (String) newGoodsMap.get("goods_publisher_comment"));
            ps.setString(18, (String) newGoodsMap.get("goods_recommendation"));
            ps.setString(19, (String) newGoodsMap.get("goods_contents_order"));
        });

        return goods_id; // 생성된 ID 반환
    }

    // 2. 이미지 리스트 삽입 (반복문 처리)
    public void insertGoodsImageFile(List<ImageFileDto> fileList) {
        String sql = "INSERT INTO t_goods_detail_image (image_id, goods_id, fileName, fileType, reg_id) " +
                     "VALUES (seq_image_id.nextval, ?, ?, ?, ?)";
        
        jdbcTemplate.batchUpdate(sql, fileList, 100, (ps, dto) -> {
            ps.setInt(1, dto.getGoods_id());
            ps.setString(2, dto.getFileName());
            ps.setString(3, dto.getFileType());
            ps.setString(4, dto.getReg_id());
        });
    }

    // 3. 상품 목록 조회
    public List<GoodsDto> selectNewGoodsList(Map<String, Object> map) {
        String sql = "SELECT * FROM ( " +
                     "  SELECT rowNum as recNum, g.goods_id, g.goods_title, g.goods_writer, g.goods_publisher, g.goods_sales_price, d.fileName AS goods_fileName, " +
                     "         to_char(g.goods_creDate,'YYYY-MM-DD') as goods_creDate, to_char(g.goods_published_date,'YYYY-MM-DD') as goods_published_date " +
                     "  FROM t_shopping_goods g, t_goods_detail_image d " +
                     "  WHERE g.goods_id = d.goods_id AND d.filetype = 'main_image' " +
                     "  AND to_char(g.goods_creDate,'YYYY-MM-DD') BETWEEN ? AND ? ORDER BY goods_creDate DESC " +
                     ") WHERE recNum BETWEEN (? - 1) * 100 + (? - 1) * 10 + 1 AND (? - 1) * 100 + ? * 10";
    
        return jdbcTemplate.query(sql, new BeanPropertyRowMapper<>(GoodsDto.class), 
                map.get("beginDate"), map.get("endDate"), 
                map.get("section"), map.get("pageNum"), map.get("section"), map.get("pageNum"));
    }

    // 4. 상품 상세 조회
    public GoodsDto selectGoodsDetail(int goods_id) {
        String sql = "SELECT * FROM t_shopping_goods WHERE goods_id = ?";
        try {
            return jdbcTemplate.queryForObject(sql, new BeanPropertyRowMapper<>(GoodsDto.class), goods_id);
        } catch (Exception e) {
            return null; // 데이터가 없으면 null 반환 (상황에 맞게 처리)
        }
    }

    // 5. 이미지 리스트 조회
    public List<ImageFileDto> selectGoodsImageFileList(int goods_id) {
        String sql = "SELECT * FROM t_goods_detail_image WHERE goods_id = ?";
        return jdbcTemplate.query(sql, new BeanPropertyRowMapper<>(ImageFileDto.class), goods_id);
    }

    // 6. 업데이트 및 삭제 (단건/리스트 반복)
    public void updateGoodsInfo(Map<String, Object> map) {
        StringBuilder sql = new StringBuilder("UPDATE t_shopping_goods SET ");
        List<Object> params = new ArrayList<>();
        String[] columns = {"goods_sort", "goods_title", "goods_writer", "goods_publisher", "goods_price", "goods_status"}; // 수정 가능한 컬럼 나열
    
        for (String col : columns) {
            if (map.get(col) != null) {
                sql.append(col).append(" = ?, ");
                params.add(map.get(col));
            }
        }
        sql.setLength(sql.length() - 2); // 마지막 쉼표 제거
        sql.append(" WHERE goods_id = ?");
        params.add(map.get("goods_id"));
    
        jdbcTemplate.update(sql.toString(), params.toArray());
    }

    public List<OrderDto> selectOrderGoodsList(Map<String, Object> map) {
        // 검색 타입에 따른 동적 쿼리 조립
        StringBuilder sql = new StringBuilder(
            "SELECT * FROM (SELECT rowNum as recNum, t.* FROM (SELECT * FROM t_shopping_order " +
            "WHERE to_char(pay_order_time,'yyyy-mm-dd') BETWEEN ? AND ? ");
        
        // 검색 타입이 있다면 추가
        if (map.get("search_type") != null && !map.get("search_type").toString().isEmpty()) {
            sql.append(" AND ").append(map.get("search_type")).append(" = ? ");
        }
        
        sql.append(" ORDER BY PAY_ORDER_TIME DESC) t) WHERE recNum BETWEEN (? - 1) * 100 + (? - 1) * 10 + 1 AND (? - 1) * 100 + ? * 10");

        // 파라미터 구성 (검색어 여부에 따라 유동적)
        if (map.get("search_type") != null && !map.get("search_type").toString().isEmpty()) {
            return jdbcTemplate.query(sql.toString(), new BeanPropertyRowMapper<>(OrderDto.class), 
                map.get("beginDate"), map.get("endDate"), map.get("search_word"), 
                map.get("section"), map.get("pageNum"), map.get("section"), map.get("pageNum"));
        } else {
            return jdbcTemplate.query(sql.toString(), new BeanPropertyRowMapper<>(OrderDto.class), 
                map.get("beginDate"), map.get("endDate"), 
                map.get("section"), map.get("pageNum"), map.get("section"), map.get("pageNum"));
        }
    }

    public void updateOrderGoods(Map<String, Object> map) {
        String sql = "UPDATE t_shopping_order SET delivery_state = ?, delivery_address = ? WHERE order_id = ?";
        jdbcTemplate.update(sql, map.get("delivery_state"), map.get("delivery_address"), map.get("order_id"));
    }

    public void updateGoodsImage(List<ImageFileDto> imageFileList) {
        String sql = "UPDATE t_goods_detail_image SET fileName = ? WHERE goods_id = ? AND image_id = ?";
        for (ImageFileDto dto : imageFileList) {
            jdbcTemplate.update(sql, dto.getFileName(), dto.getGoods_id(), dto.getImage_id());
        }
    }

    public void deleteGoodsImage(List<ImageFileDto> fileList) {
        String sql = "DELETE FROM t_goods_detail_image WHERE image_id = ?";
        
        jdbcTemplate.batchUpdate(sql, fileList, fileList.size(), (ps, dto) -> {
            ps.setInt(1, dto.getImage_id());
        });
    }
}