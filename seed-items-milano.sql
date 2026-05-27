-- =====================================================================
-- Resto Tracker — initial item seed for Milano Pizzeria (Osgoode)
-- =====================================================================
-- Derived from the menu at mosgoode.milanopizzeria.ca/menu.
-- Idempotent: re-running won't duplicate items.
-- Edit the lists freely; delete what you don't carry, add what you do.
-- Units are suggestions ("kg", "case", "jug" etc.) — fully optional.
-- Run AFTER supabase-schema.sql.
-- =====================================================================

-- ---------------------------------------------------------------------
-- FRIDGE — fresh produce, dairy, deli meats, opened sauces
-- ---------------------------------------------------------------------
insert into items (restaurant_id, category_id, name, unit, sort_order)
select 'milano-pizzeria', cat.id, x.name, x.unit, x.sort_order
from (values
  -- Produce
  ('Romaine lettuce',            'case',  10),
  ('Iceberg lettuce',            'case',  11),
  ('Tomatoes',                   'case',  12),
  ('Cucumbers',                  'case',  13),
  ('Green peppers',              'case',  14),
  ('Red onions',                 'bag',   15),
  ('Yellow onions',              'bag',   16),
  ('Hot peppers (fresh)',        'lb',    17),
  ('Mushrooms',                  'case',  18),
  ('Pickled turnip',             'jar',   19),
  ('Dill pickles (sliced)',      'pail',  20),
  -- Dairy
  ('Mozzarella cheese',          'kg',    30),
  ('Milano cheese blend',        'kg',    31),
  ('Cheddar (shredded)',         'kg',    32),
  ('Parmesan cheese',            'kg',    33),
  ('Feta cheese',                'kg',    34),
  ('Cheese curds (St. Albert)',  'kg',    35),
  ('Butter',                     'kg',    36),
  ('Milk',                       '4L',    37),
  ('Cream',                      'L',     38),
  ('Eggs',                       'dozen', 39),
  ('Sour cream',                 'tub',   40),
  -- Proteins
  ('Pepperoni (sliced)',         'kg',    50),
  ('Bacon',                      'kg',    51),
  ('Pancetta',                   'kg',    52),
  ('Italian sausage',            'kg',    53),
  ('Salami',                     'kg',    54),
  ('Ham (deli)',                 'kg',    55),
  ('Turkey (deli)',              'kg',    56),
  ('Smoked meat',                'kg',    57),
  ('Ground beef',                'kg',    58),
  ('Chicken breast (raw)',       'kg',    59),
  ('Donair beef cone',           'kg',    60),
  ('Shawarma chicken cone',      'kg',    61),
  ('Pulled pork',                'kg',    62),
  ('Hamburger patties',          'case',  63),
  -- Sauces / dressings (opened, in walk-in)
  ('Pizza sauce (opened)',       'pail',  70),
  ('Marinara (opened)',          'jar',   71),
  ('BBQ sauce',                  'jug',   72),
  ('Garlic dip (creamy)',        'jug',   73),
  ('Garlic pesto',               'jar',   74),
  ('Ranch dressing',             'jug',   75),
  ('Peppercorn ranch',           'jug',   76),
  ('Caesar dressing',            'jug',   77),
  ('Blue cheese dressing',       'jug',   78),
  ('Mayo',                       'jug',   79),
  ('Mustard',                    'jug',   80),
  ('Ketchup',                    'jug',   81),
  ('Hot sauce',                  'jug',   82),
  ('Sweet chili Thai sauce',     'jug',   83),
  ('Honey garlic sauce',         'jug',   84),
  ('Plum sauce',                 'jug',   85),
  ('Sweet sauce (donair)',       'jug',   86),
  ('Tartar sauce',               'jug',   87),
  ('Cocktail sauce',             'jug',   88),
  ('Hummus',                     'tub',   89),
  ('Coleslaw (prepared)',        'tub',   90),
  ('Gravy (prepared)',           'L',     91)
) as x(name, unit, sort_order)
cross join (
  select id from categories where restaurant_id = 'milano-pizzeria' and slug = 'fridge'
) as cat
where not exists (
  select 1 from items i
  where i.restaurant_id = 'milano-pizzeria' and i.category_id = cat.id and i.name = x.name
);

-- ---------------------------------------------------------------------
-- FREEZER — frozen apps, proteins, desserts
-- ---------------------------------------------------------------------
insert into items (restaurant_id, category_id, name, unit, sort_order)
select 'milano-pizzeria', cat.id, x.name, x.unit, x.sort_order
from (values
  ('French fries',                'case',  10),
  ('Onion rings',                 'case',  11),
  ('Tater tots (regular)',        'case',  12),
  ('Tater tots (spicy)',          'case',  13),
  ('Jalapeño poppers',            'case',  20),
  ('Breaded mushroom caps',       'case',  21),
  ('Breaded zucchini',            'case',  22),
  ('Mozzarella cheese sticks',    'case',  23),
  ('Breaded dill pickles',        'case',  24),
  ('Chicken wings (raw)',         'case',  30),
  ('Boneless chicken bites',      'case',  31),
  ('Chicken fingers',             'case',  32),
  ('Southern fried chicken',      'case',  33),
  ('Volvo breaded chicken',       'case',  34),
  ('Beyond Meat patties',         'box',   35),
  ('Beyond Meat chicken tenders', 'box',   36),
  ('Meatballs',                   'case',  37),
  ('Breaded fish fillets',        'case',  38),
  ('Shrimp',                      'case',  39),
  ('Mini donut batter',           'case',  50),
  ('New York cheesecake',         'each',  51),
  ('Mocha swirl cake',            'each',  52),
  ('Pita bread (backup)',         'bag',   60),
  ('Pizza dough (backup)',        'each',  61)
) as x(name, unit, sort_order)
cross join (
  select id from categories where restaurant_id = 'milano-pizzeria' and slug = 'freezer'
) as cat
where not exists (
  select 1 from items i
  where i.restaurant_id = 'milano-pizzeria' and i.category_id = cat.id and i.name = x.name
);

-- ---------------------------------------------------------------------
-- DRY — pantry: spices, canned goods, pasta, breads, oils
-- ---------------------------------------------------------------------
insert into items (restaurant_id, category_id, name, unit, sort_order)
select 'milano-pizzeria', cat.id, x.name, x.unit, x.sort_order
from (values
  -- Pasta / grains
  ('Spaghetti pasta',             'case',  10),
  ('Lasagna noodles',             'case',  11),
  ('Long-grain rice',             'bag',   12),
  -- Bread
  ('Pita bread',                  'bag',   20),
  ('Hamburger buns',              'bag',   21),
  ('Sub rolls 12"',               'case',  22),
  -- Canned / jarred
  ('Pizza sauce (sealed)',        'case',  30),
  ('Crushed tomatoes',            'case',  31),
  ('Marinara (sealed)',           'case',  32),
  ('Sliced black olives',         'case',  33),
  ('Sliced green olives',         'case',  34),
  ('Pineapple chunks',            'case',  35),
  ('Hot pepper rings (jarred)',   'jar',   36),
  ('Salsa',                       'jar',   37),
  -- Spices
  ('Salt',                        'bag',   50),
  ('Black pepper',                'tub',   51),
  ('Oregano (dried)',             'tub',   52),
  ('Basil (dried)',               'tub',   53),
  ('Garlic powder',               'tub',   54),
  ('Onion powder',                'tub',   55),
  ('Paprika',                     'tub',   56),
  ('Crushed chilies',             'tub',   57),
  ('Italian seasoning',           'tub',   58),
  ('Cinnamon',                    'tub',   59),
  -- Oils & vinegars
  ('Fryer oil',                   'jug',   70),
  ('Olive oil',                   'jug',   71),
  ('White vinegar',               'jug',   72),
  -- Breading / chips
  ('Bread crumbs',                'bag',   80),
  ('Tortilla / nacho chips',      'bag',   81),
  ('Cornmeal',                    'bag',   82)
) as x(name, unit, sort_order)
cross join (
  select id from categories where restaurant_id = 'milano-pizzeria' and slug = 'dry'
) as cat
where not exists (
  select 1 from items i
  where i.restaurant_id = 'milano-pizzeria' and i.category_id = cat.id and i.name = x.name
);

-- ---------------------------------------------------------------------
-- DRINKS — pop, juice, water
-- ---------------------------------------------------------------------
insert into items (restaurant_id, category_id, name, unit, sort_order)
select 'milano-pizzeria', cat.id, x.name, x.unit, x.sort_order
from (values
  -- 591 ml bottles
  ('Pepsi 591ml',                 'case',  10),
  ('Diet Pepsi 591ml',            'case',  11),
  ('Mountain Dew 591ml',          'case',  12),
  ('Dr Pepper 591ml',             'case',  13),
  ('Root Beer 591ml',             'case',  14),
  ('Orange Crush 591ml',          'case',  15),
  ('Grape Crush 591ml',           'case',  16),
  ('Cream Soda 591ml',            'case',  17),
  ('Ginger Ale 591ml',            'case',  18),
  ('7 Up 591ml',                  'case',  19),
  ('Iced Tea 591ml',              'case',  20),
  -- 2 L
  ('Pepsi 2L',                    'case',  30),
  ('Diet Pepsi 2L',               'case',  31),
  ('7 Up 2L',                     'case',  32),
  -- Water
  ('Aquafina water 591ml',        'case',  40),
  -- Juice
  ('Dole Apple juice',            'case',  50),
  ('Dole Orange juice',           'case',  51),
  ('Dole Strawberry Kiwi juice',  'case',  52),
  ('Dole Mango Passion juice',    'case',  53),
  -- Gatorade
  ('Gatorade Red',                'case',  60),
  ('Gatorade Blue',               'case',  61),
  ('Gatorade Green',              'case',  62),
  ('Gatorade Orange',             'case',  63)
) as x(name, unit, sort_order)
cross join (
  select id from categories where restaurant_id = 'milano-pizzeria' and slug = 'drinks'
) as cat
where not exists (
  select 1 from items i
  where i.restaurant_id = 'milano-pizzeria' and i.category_id = cat.id and i.name = x.name
);

-- ---------------------------------------------------------------------
-- BAKING — dough + donuts + garlic bread specifics
-- ---------------------------------------------------------------------
insert into items (restaurant_id, category_id, name, unit, sort_order)
select 'milano-pizzeria', cat.id, x.name, x.unit, x.sort_order
from (values
  ('Pizza flour (high-gluten)',   '20kg',  10),
  ('All-purpose flour',           'bag',   11),
  ('Yeast (instant)',             'lb',    12),
  ('Sugar (white)',               'bag',   13),
  ('Dough conditioner',           'tub',   14),
  ('Cornmeal (for peel)',         'bag',   15),
  ('Donut mix',                   'bag',   20),
  ('Cinnamon sugar coating',      'bag',   21),
  ('Icing sugar',                 'bag',   22),
  ('Crushed Oreo topping',        'bag',   23),
  ('Crushed Fruit Loops topping', 'bag',   24),
  ('Toasted coconut topping',     'bag',   25),
  ('Garlic butter spread',        'tub',   30),
  ('Parsley flakes (dried)',      'tub',   31)
) as x(name, unit, sort_order)
cross join (
  select id from categories where restaurant_id = 'milano-pizzeria' and slug = 'baking'
) as cat
where not exists (
  select 1 from items i
  where i.restaurant_id = 'milano-pizzeria' and i.category_id = cat.id and i.name = x.name
);

-- ---------------------------------------------------------------------
-- CLEANING — cleaning chemicals, paper goods, take-out packaging
-- ---------------------------------------------------------------------
insert into items (restaurant_id, category_id, name, unit, sort_order)
select 'milano-pizzeria', cat.id, x.name, x.unit, x.sort_order
from (values
  -- Cleaning chemicals
  ('Dish soap',                   'jug',   10),
  ('Kitchen degreaser',           'jug',   11),
  ('All-purpose cleaner',         'jug',   12),
  ('Sanitizer (food-safe)',       'jug',   13),
  ('Bleach',                      'jug',   14),
  ('Floor cleaner',               'jug',   15),
  ('Stainless steel cleaner',     'bottle',16),
  ('Dishwasher detergent',        'pail',  17),
  ('Hand soap',                   'jug',   18),
  ('Hand sanitizer',              'jug',   19),
  -- Disposables
  ('Paper towels',                'case',  30),
  ('Toilet paper',                'case',  31),
  ('Garbage bags (large)',        'box',   32),
  ('Garbage bags (small)',        'box',   33),
  ('Nitrile gloves',              'box',   34),
  ('Sponges / scrub pads',        'pack',  35),
  ('Cleaning rags',               'pack',  36),
  -- Wraps
  ('Aluminum foil',               'roll',  50),
  ('Plastic wrap',                'roll',  51),
  ('Parchment paper',             'roll',  52),
  -- Take-out packaging
  ('Pizza boxes — small',         'case',  60),
  ('Pizza boxes — medium',        'case',  61),
  ('Pizza boxes — large',         'case',  62),
  ('Pizza boxes — x-large',       'case',  63),
  ('Clamshell containers',        'case',  64),
  ('Soup cups + lids',            'case',  65),
  ('Wing containers',             'case',  66),
  ('Salad bowls + lids',          'case',  67),
  ('Plastic cutlery',             'case',  68),
  ('Napkins',                     'case',  69),
  ('Straws',                      'case',  70),
  ('Paper take-out bags',         'case',  71),
  ('Plastic bags',                'case',  72)
) as x(name, unit, sort_order)
cross join (
  select id from categories where restaurant_id = 'milano-pizzeria' and slug = 'cleaning'
) as cat
where not exists (
  select 1 from items i
  where i.restaurant_id = 'milano-pizzeria' and i.category_id = cat.id and i.name = x.name
);
