package kr.ac.kopo.movie.dao;

import java.util.List;
import java.util.Map;

import kr.ac.kopo.movie.vo.MovieVO;

public interface MovieDAO {

	List<MovieVO> selectList();

	MovieVO selectOne(int movieNo);

	List<MovieVO> searchByKeyword(String keyword);

	void updateStats(MovieVO movieVO);

	List<MovieVO> selectByGenre(String genre);

	List<MovieVO> selectTopRated();

	List<MovieVO> selectMostReviewed();

	List<MovieVO> selectNewMovies();

	List<MovieVO> selectByGenreLimit(Map<String, Object> params);

	/** 정렬 조건별 목록 조회 */
	List<MovieVO> selectListSorted(Map<String, Object> params);

	/** 자동완성용 제목 검색 */
	List<MovieVO> selectForAutocomplete(String keyword);

	/** 전체 영화 개수 (페이지네이션용) */
	int selectTotalCount();

	/** 국가+장르별 제한 조회 (한국 드라마 섹션용) */
	List<MovieVO> selectByCountryGenreLimit(Map<String, Object> params);

	List<MovieVO> selectByDirector(String director);

	void insert(MovieVO movieVO);
	void update(MovieVO movieVO);
	void delete(int movieNo);
}
