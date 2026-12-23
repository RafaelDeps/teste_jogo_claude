extends GdUnitTestSuite
## Garante que o projeto roda no ritmo fixo de que as regras da luta dependem.


func test_simulacao_roda_a_60_passos_por_segundo() -> void:
	assert_int(Engine.physics_ticks_per_second).is_equal(60)
