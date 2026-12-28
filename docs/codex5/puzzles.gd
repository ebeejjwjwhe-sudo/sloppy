extends RefCounted

# Satırlar soldan sağa, yukarıdan aşağıya. Pozitif yön sağa veya aşağıya.
const LEVELS := [
	{
		"name": "DİKİŞ", "moves": 1,
		"start": "...#.......#.....#......#...",
		"goal":  "...#......#......#......#...",
		"solution": [Vector3i(0, 1, -1)],
	},
	{
		"name": "ŞERİT", "moves": 1,
		"start": ".......###.###...#..........",
		"goal":  ".......#######..............",
		"solution": [Vector3i(1, 3, -1)],
	},
	{
		"name": "MERDİVEN", "moves": 2,
		"start": ".....####..###.#######.#####",
		"goal":  ".....##...####.#############",
		"solution": [Vector3i(1, 1, 1), Vector3i(0, 1, -1)],
	},
	{
		"name": "PENCERE", "moves": 2,
		"start": "########.##..###..#..##.####",
		"goal":  "########..#..##..#..########",
		"solution": [Vector3i(0, 2, -1), Vector3i(1, 2, -1)],
	},
	{
		"name": "TAÇ", "moves": 3,
		"start": "#.#..###.#.##..#####..#####.",
		"goal":  "#..#..###.#.##.#####..#####.",
		"solution": [Vector3i(0, 1, 1), Vector3i(1, 0, 1), Vector3i(0, 0, 1)],
	},
	{
		"name": "KALP", "moves": 3,
		"start": "..##..########..####..#####.",
		"goal":  ".##.##.#######.#####...###..",
		"solution": [Vector3i(1, 5, -1), Vector3i(0, 0, -1), Vector3i(1, 1, 1)],
	},
	{
		"name": "KUM SAATİ", "moves": 4,
		"start": "#######.#.##....###..#######",
		"goal":  "#######..###....###..#######",
		"solution": [Vector3i(1, 2, 1), Vector3i(0, 2, -1), Vector3i(1, 1, -1), Vector3i(0, 2, 1)],
	},
	{
		"name": "KELEBEK", "moves": 4,
		"start": "#...####.#####.###.####..###",
		"goal":  "##...#########.#####.##...##",
		"solution": [Vector3i(1, 4, 1), Vector3i(0, 0, 1), Vector3i(1, 1, 1), Vector3i(0, 2, -1)],
	},
	{
		"name": "ÇAPA", "moves": 5,
		"start": "...###..#.#.....#...#.#####.",
		"goal":  "..###.....#...#..#..#.#####.",
		"solution": [Vector3i(0, 1, 1), Vector3i(1, 2, 1), Vector3i(0, 1, -1), Vector3i(1, 5, -1), Vector3i(0, 2, 1)],
	},
	{
		"name": "KİLİM", "moves": 5,
		"start": "######..##.###..#.##..##.#.#",
		"goal":  "#.###.#.##.##..##.##.#.###.#",
		"solution": [Vector3i(1, 5, 1), Vector3i(0, 3, -1), Vector3i(1, 6, -1), Vector3i(0, 3, -1), Vector3i(1, 1, 1)],
	},
]
