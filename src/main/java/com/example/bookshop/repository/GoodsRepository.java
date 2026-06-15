package com.example.bookshop.repository;

import com.example.bookshop.dto.GoodsDto;
import com.example.bookshop.dto.ImageFileDto;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.BeanPropertyRowMapper;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
@RequiredArgsConstructor
public class GoodsRepository {

    private final JdbcTemplate jdbcTemplate;

    // 1. 상품 목록 조회 (AS goods_fileName 추가)
    public List<GoodsDto> selectGoodsList(String goodsStatus) {
        String sql = "SELECT * FROM (SELECT g.*, d.fileName AS goods_fileName FROM t_shopping_goods g, t_goods_detail_image d " +
                     "WHERE g.goods_id = d.goods_id AND d.filetype = 'main_image' AND g.goods_status = ? " +
                     "ORDER BY g.goods_creDate DESC) WHERE rowNum < 16";
        return jdbcTemplate.query(sql, new BeanPropertyRowMapper<>(GoodsDto.class), goodsStatus);
    }

    // 2. 상품 상세 정보 (AS goods_fileName 추가)
    public GoodsDto selectGoodsDetail(String goods_id) {
        String sql = "SELECT g.*, d.fileName AS goods_fileName FROM t_shopping_goods g, t_goods_detail_image d " +
                     "WHERE g.goods_id = d.goods_id AND d.filetype = 'main_image' AND g.goods_id = ? ORDER BY g.goods_id";
        return jdbcTemplate.queryForObject(sql, new BeanPropertyRowMapper<>(GoodsDto.class), goods_id);
    }

    // 3. 상세 이미지 목록 (여기는 ImageFileDto가 fileName을 그대로 쓸 가능성이 높으므로 그대로 유지)
    public List<ImageFileDto> selectGoodsDetailImage(String goods_id) {
        String sql = "SELECT * FROM t_goods_detail_image WHERE fileType != 'main_image' AND goods_id = ?";
        return jdbcTemplate.query(sql, new BeanPropertyRowMapper<>(ImageFileDto.class), goods_id);
    }

    // 4. 검색어 상품 조회 (AS goods_fileName 추가)
    public List<GoodsDto> selectGoodsBySearchWord(String searchWord) {
        String sql = "SELECT g.*, d.fileName AS goods_fileName FROM t_shopping_goods g, t_goods_detail_image d " +
                     "WHERE g.goods_id = d.goods_id AND d.filetype = 'main_image' " +
                     "AND g.goods_title LIKE ? ORDER BY g.goods_creDate DESC";
        return jdbcTemplate.query(sql, new BeanPropertyRowMapper<>(GoodsDto.class), "%" + searchWord + "%");
    }

    // 5. 키워드 자동 완성용 (변경 불필요)
    public List<String> selectKeywordSearch(String keyword) {
        String sql = "SELECT goods_title FROM t_shopping_goods WHERE goods_title LIKE ? ORDER BY goods_creDate DESC";
        return jdbcTemplate.queryForList(sql, String.class, "%" + keyword + "%");
    }
    // 6. 특정 카테고리(goods_sort)별 상품 조회
    public List<GoodsDto> selectGoodsBySort(String goodsSort) {
        String sql = "SELECT g.*, d.fileName AS goods_fileName FROM t_shopping_goods g, t_goods_detail_image d " +
                 "WHERE g.goods_id = d.goods_id AND d.filetype = 'main_image' AND g.goods_sort = ? " +
                 "ORDER BY g.goods_creDate DESC";
    return jdbcTemplate.query(sql, new BeanPropertyRowMapper<>(GoodsDto.class), goodsSort);
}
}