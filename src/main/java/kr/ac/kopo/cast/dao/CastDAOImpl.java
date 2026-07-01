package kr.ac.kopo.cast.dao;

import java.util.List;

import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import kr.ac.kopo.cast.vo.CastVO;
import kr.ac.kopo.movie.vo.MovieVO;

@Repository
public class CastDAOImpl implements CastDAO {

	@Autowired
	private SqlSessionTemplate sqlSession;

	@Override
	public List<CastVO> selectByMovie(int movieNo) {
		return sqlSession.selectList("cast.dao.CastDAO.selectByMovie", movieNo);
	}

	@Override
	public List<MovieVO> selectMoviesByActor(String actorName) {
		return sqlSession.selectList("cast.dao.CastDAO.selectMoviesByActor", actorName);
	}
}
