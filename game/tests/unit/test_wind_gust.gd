# ABOUTME: Unit tests for WindGust, the damped-spring gust model ported from common/wind.glsl.
# ABOUTME: Covers zero guards, periodicity, bounds, deterministic traits, and spatial lag.
extends GdUnitTestSuite


func test_zero_intensity_or_period_returns_zero() -> void:
	assert_vector(WindGust.response(1.5, 4.0, 0.0)).is_equal(Vector3.ZERO)
	assert_vector(WindGust.response(1.5, 0.0, 0.8)).is_equal(Vector3.ZERO)
	(
		assert_vector(WindGust.sample_at(1.5, Vector2(100, 20), 0.0, 0.8, Vector2(0.01, 0), 1))
		. is_equal(Vector3.ZERO)
	)


func test_response_is_periodic_over_period() -> void:
	var period := 4.5
	var first := WindGust.response(1.1, period, 0.75, 0.4)
	var again := WindGust.response(1.1 + period, period, 0.75, 0.4)
	assert_bool(first.is_equal_approx(again)).is_true()


func test_response_peaks_and_stays_bounded() -> void:
	var max_bend := 0.0
	for step: int in range(40):
		var t := float(step) * 0.1
		var sample := WindGust.response(t, 4.0, 1.0)
		max_bend = maxf(max_bend, absf(sample.x))
		assert_float(absf(sample.x)).is_less_equal(1.5)
	assert_float(max_bend).is_greater(0.1)


func test_sample_at_varies_deterministically_with_id_and_position() -> void:
	var wave := Vector2(0.004, 0.0)
	var a := WindGust.sample_at(1.2, Vector2(0.0, 0.0), 4.0, 0.8, wave, 10)
	var a_again := WindGust.sample_at(1.2, Vector2(0.0, 0.0), 4.0, 0.8, wave, 10)
	var b := WindGust.sample_at(1.2, Vector2(200.0, 0.0), 4.0, 0.8, wave, 10)
	var c := WindGust.sample_at(1.2, Vector2(0.0, 0.0), 4.0, 0.8, wave, 42)
	assert_bool(a.is_equal_approx(a_again)).is_true()
	assert_bool(a.is_equal_approx(b)).is_false()
	assert_bool(a.is_equal_approx(c)).is_false()
