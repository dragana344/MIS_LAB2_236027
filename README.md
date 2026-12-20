# Рецепти - TheMealDB (Лабораториска вежба 2)

Flutter апликација за преглед и пребарување на рецепти преку **TheMealDB API**.

## Функционалности
- **Почетен екран (Категории):** Приказ на сите категории со слика, име и краток опис + пребарување на категории.
- **Јадења по категорија (Grid приказ):** Приказ на сите јадења од избраната категорија во Grid layout + пребарување преку `search.php?s={query}`.
- **Детален приказ на рецепт:** Приказ на слика, име, категорија/потекло, состојки со количини, инструкции за подготовка и YouTube видео линк.
- **Рецепт на денот:** Копче во `AppBar` за приказ на рандом рецепт на денот (`random.php`).

## Структура на проектот (`lib/`)
- `models/` — `category.dart`, `meal.dart`
- `services/` — `meal_api_service.dart`
- `widgets/` — `category_card.dart`, `meal_grid_item.dart`
- `screens/` — `categories_screen.dart`, `category_meals_screen.dart`, `meal_detail_screen.dart`

## Екрани (Screenshots)

| Почетен екран (Категории) | Пребарување на категории | Јадења по категорија (Grid) |
| :---: | :---: | :---: |
| <img src="screenshots/01_poceten_ekran_kategorii.png" width="250"/> | <img src="screenshots/02_prebaruvanje_kategorii.png" width="250"/> | <img src="screenshots/03_jadenja_po_kategorija_grid.png" width="250"/> |

| Пребарување во категорија | Детален рецепт | Состојки и инструкции | Рецепт на денот |
| :---: | :---: | :---: | :---: |
| <img src="screenshots/04_prebaruvanje_jadenja_vo_kategorija.png" width="210"/> | <img src="screenshots/05_detalen_recept.png" width="210"/> | <img src="screenshots/06_detalen_recept_sostojki_instrukcii.png" width="210"/> | <img src="screenshots/07_recept_na_denot.png" width="210"/> |
