package kr.ac.kopo.cast.dao;

import java.util.List;
import kr.ac.kopo.cast.vo.CastVO;
import kr.ac.kopo.movie.vo.MovieVO;

public interface CastDAO {

	/** 영화별 출연진 조회 */
	List<CastVO> selectByMovie(int movieNo);

	/** 배우 이름으로 영화 검색 */
	List<MovieVO> selectMoviesByActor(String actorName);
}
