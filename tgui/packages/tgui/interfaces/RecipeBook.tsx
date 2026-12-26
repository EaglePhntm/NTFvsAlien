import { useMemo, useState } from 'react';
import {
  Box,
  Button,
  Icon,
  Input,
  NoticeBox,
  Section,
  Stack,
  Tabs,
} from 'tgui-core/components';
import { classes } from 'tgui-core/react';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type AtomData = {
  name: string;
  is_reagent: boolean;
};

type Recipe = {
  ref: string;
  icon: string;
  name: string;
  desc?: string;
  category?: string;
  non_craftable?: boolean;
  reqs?: Record<string, number>;
  chem_catalysts?: Record<string, number>;
  tool_behaviors?: string[];
  tool_paths?: number[];
  machinery?: number[];
  structures?: number[];
  steps?: string[];
  foodtypes?: string[];
};

type Data = {
  recipes: Recipe[];
  categories: string[];
  atom_data: AtomData[];
  can_make: string[] | null;
};

const CATEGORY_ICONS: Record<string, string> = {
  Breads: 'bread-slice',
  Burgers: 'burger',
  Cakes: 'cake-candles',
  'Egg-Based Food': 'egg',
  Frozen: 'ice-cream',
  'Lizard Food': 'dragon',
  Meats: 'bacon',
  'Mexican Food': 'pepper-hot',
  'Misc. Food': 'shapes',
  'Mothic Food': 'shirt',
  Pastries: 'cookie',
  Pies: 'chart-pie',
  Pizzas: 'pizza-slice',
  Salads: 'leaf',
  Sandwiches: 'hotdog',
  Seafood: 'fish',
  Soups: 'mug-hot',
  Spaghettis: 'wheat-awn',
};

const BASICS = 'Kitchen basics';
const POSSIBLE = 'What can I make?';
const BOOKMARKS = 'Bookmarks';
/** More rows than this are slow to draw, and nobody reads that far. */
const MAX_ROWS = 80;

/** The number in an icon's class, which is what other recipes call this dish. */
const dishId = (recipe: Recipe) => recipe.icon.split(' a').pop() || '';

export const RecipeBook = () => {
  const { act, data } = useBackend<Data>();
  const { recipes = [], categories = [], atom_data = [], can_make } = data;
  const [chapter, setChapter] = useState(BASICS);
  const [search, setSearch] = useState('');
  const [openRef, setOpenRef] = useState('');
  const [history, setHistory] = useState<string[]>([]);
  const [bookmarks, setBookmarks] = useState<string[]>([]);

  const { byRef, madeBy, usedIn } = useMemo(() => {
    const byRef: Record<string, Recipe> = {};
    const madeBy: Record<string, string> = {};
    const usedIn: Record<string, Recipe[]> = {};
    for (const recipe of recipes) {
      byRef[recipe.ref] = recipe;
      madeBy[dishId(recipe)] ||= recipe.ref;
      for (const id of Object.keys(recipe.reqs || {})) {
        (usedIn[id] ||= []).push(recipe);
      }
    }
    return { byRef, madeBy, usedIn };
  }, [recipes]);

  const query = search.trim().toLowerCase();
  const rows = useMemo(() => {
    let found: Recipe[];
    if (query) {
      const matches = (id: string) =>
        atom_data[Number(id) - 1]?.name?.toLowerCase().includes(query);
      found = recipes.filter(
        (recipe) =>
          recipe.name.toLowerCase().includes(query) ||
          Object.keys(recipe.reqs || {}).some(matches),
      );
    } else if (chapter === POSSIBLE) {
      found = recipes.filter((recipe) => can_make?.includes(recipe.ref));
    } else if (chapter === BOOKMARKS) {
      found = recipes.filter((recipe) => bookmarks.includes(recipe.ref));
    } else {
      found = recipes.filter((recipe) => recipe.category === chapter);
    }
    return found.sort((a, b) => a.name.localeCompare(b.name));
  }, [recipes, atom_data, query, chapter, can_make, bookmarks]);

  const open = (ref: string) => {
    if (openRef && openRef !== ref) {
      setHistory([...history, openRef]);
    }
    setOpenRef(ref);
  };
  const goBack = () => {
    setOpenRef(history[history.length - 1] || '');
    setHistory(history.slice(0, -1));
  };
  const turnTo = (name: string) => {
    setChapter(name);
    setSearch('');
    if (name === POSSIBLE) {
      act('look_around');
    }
  };
  const toggleBookmark = (ref: string) =>
    setBookmarks(
      bookmarks.includes(ref)
        ? bookmarks.filter((other) => other !== ref)
        : [...bookmarks, ref],
    );

  const recipe = byRef[openRef];
  const showBasics = chapter === BASICS && !query;

  return (
    <Window width={900} height={640} title="Chef Recipes">
      <Window.Content>
        <Stack fill>
          <Stack.Item width="185px">
            <Section fill scrollable title="Contents">
              <Tabs vertical>
                {[
                  { name: BASICS, icon: 'book-open' },
                  { name: POSSIBLE, icon: 'utensils' },
                  { name: BOOKMARKS, icon: 'bookmark' },
                ].map((entry) => (
                  <Tabs.Tab
                    key={entry.name}
                    icon={entry.icon}
                    selected={!query && chapter === entry.name}
                    onClick={() => turnTo(entry.name)}
                  >
                    {entry.name}
                  </Tabs.Tab>
                ))}
                {[...categories].sort().map((name) => (
                  <Tabs.Tab
                    key={name}
                    icon={CATEGORY_ICONS[name] || 'circle'}
                    selected={!query && chapter === name}
                    onClick={() => turnTo(name)}
                  >
                    {name}
                  </Tabs.Tab>
                ))}
              </Tabs>
            </Section>
          </Stack.Item>
          <Stack.Item width="265px">
            <Section
              fill
              scrollable
              title={query ? `Found ${rows.length}` : chapter}
              buttons={
                chapter === POSSIBLE &&
                !query && (
                  <Button
                    icon="rotate"
                    tooltip="Look around again"
                    onClick={() => act('look_around')}
                  />
                )
              }
            >
              <Input
                fluid
                mb={1}
                placeholder="Search dishes or ingredients..."
                value={search}
                onChange={setSearch}
              />
              {showBasics && (
                <Box color="label">
                  Pick a chapter on the left, or search for a dish or something
                  you have.
                </Box>
              )}
              {!showBasics && !rows.length && (
                <Box color="label">
                  {query && 'No dish or ingredient is called that.'}
                  {!query &&
                    chapter === POSSIBLE &&
                    'Put your ingredients and tools next to you, and look around again.'}
                  {!query &&
                    chapter === BOOKMARKS &&
                    'Bookmark a recipe to find it here. They fall out when you close the book.'}
                </Box>
              )}
              {!showBasics &&
                rows
                  .slice(0, MAX_ROWS)
                  .map((row) => (
                    <DishRow
                      key={row.ref}
                      recipe={row}
                      selected={row.ref === openRef}
                      onClick={() => open(row.ref)}
                    />
                  ))}
              {!showBasics && rows.length > MAX_ROWS && (
                <Box color="label" mt={1}>
                  And {rows.length - MAX_ROWS} more. Search for something more
                  exact to see them.
                </Box>
              )}
            </Section>
          </Stack.Item>
          <Stack.Item grow>
            {recipe && !(showBasics && !history.length && !openRef) ? (
              <Section
                fill
                scrollable
                title={<Capital>{recipe.name}</Capital>}
                buttons={
                  <>
                    <Button
                      icon="arrow-left"
                      disabled={!history.length}
                      onClick={goBack}
                    >
                      Back
                    </Button>
                    <Button
                      icon="bookmark"
                      selected={bookmarks.includes(recipe.ref)}
                      tooltip="Bookmark"
                      onClick={() => toggleBookmark(recipe.ref)}
                    />
                    <Button
                      icon="xmark"
                      tooltip="Close this recipe"
                      onClick={() => {
                        setOpenRef('');
                        setHistory([]);
                      }}
                    />
                  </>
                }
              >
                <RecipePage
                  recipe={recipe}
                  madeBy={madeBy}
                  usedIn={usedIn[dishId(recipe)]}
                  canMake={!!can_make?.includes(recipe.ref)}
                  open={open}
                />
              </Section>
            ) : (
              <Basics />
            )}
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

const Capital = ({ children }) => (
  <Box inline style={{ textTransform: 'capitalize' }}>
    {children}
  </Box>
);

type DishRowProps = {
  recipe: Recipe;
  selected?: boolean;
  onClick: () => void;
};

const DishRow = ({ recipe, selected, onClick }: DishRowProps) => (
  <Button fluid color="transparent" selected={selected} onClick={onClick}>
    <Stack align="center">
      <Stack.Item>
        <Box
          width="32px"
          height="32px"
          style={{ overflow: 'hidden' }}
          className={recipe.icon}
        />
      </Stack.Item>
      <Stack.Item grow style={{ whiteSpace: 'normal', lineHeight: 1.2 }}>
        <Capital>{recipe.name}</Capital>
      </Stack.Item>
    </Stack>
  </Button>
);

type RecipePageProps = {
  recipe: Recipe;
  madeBy: Record<string, string>;
  usedIn?: Recipe[];
  canMake: boolean;
  open: (ref: string) => void;
};

const RecipePage = ({
  recipe,
  madeBy,
  usedIn,
  canMake,
  open,
}: RecipePageProps) => {
  const places = [...(recipe.machinery || []), ...(recipe.structures || [])];
  const things = (ids: Record<string, number>) =>
    Object.entries(ids).map(([id, amount]) => (
      <Thing
        key={id}
        id={Number(id)}
        amount={amount}
        madeBy={madeBy[id] === recipe.ref ? undefined : madeBy[id]}
        open={open}
      />
    ));
  return (
    <>
      <Stack mb={1}>
        <Stack.Item>
          <Box width="80px" height="80px">
            <Box
              m="24px"
              style={{ transform: 'scale(2)' }}
              className={recipe.icon}
            />
          </Box>
        </Stack.Item>
        <Stack.Item grow>
          {!!recipe.desc && <Box italic>{recipe.desc}</Box>}
          {!!recipe.foodtypes?.length && (
            <Box color="label" mt={1} style={{ textTransform: 'capitalize' }}>
              {recipe.foodtypes.join(', ').toLowerCase()}
            </Box>
          )}
          {canMake && (
            <Box color="good" mt={1}>
              <Icon name="check" mr={1} />
              You have everything you need.
            </Box>
          )}
        </Stack.Item>
      </Stack>
      {!!recipe.reqs && <Part title="Ingredients">{things(recipe.reqs)}</Part>}
      {!!recipe.chem_catalysts && (
        <Part title="Needed, but not used up">
          {things(recipe.chem_catalysts)}
        </Part>
      )}
      {!!(recipe.tool_paths || recipe.tool_behaviors) && (
        <Part title="Tools">
          {recipe.tool_paths?.map((id) => <Thing key={id} id={id} />)}
          {recipe.tool_behaviors?.map((tool) => (
            <Box key={tool} my={0.5}>
              <Box
                inline
                verticalAlign="middle"
                mr={1}
                className={classes(['crafting32x32', tool.replace(/ /g, '')])}
              />
              <Box inline verticalAlign="middle">
                <Capital>{tool}</Capital>
              </Box>
            </Box>
          ))}
        </Part>
      )}
      {!!places.length && (
        <Part title="Where">
          {places.map((id) => (
            <Thing key={id} id={id} />
          ))}
        </Part>
      )}
      <Part title="How">
        <ol style={{ margin: 0, paddingLeft: '20px' }}>
          {recipe.steps?.map((step) => <li key={step}>{step}</li>)}
          {!recipe.non_craftable && (
            <li>
              Put everything next to you, open the crafting menu, switch it to
              Cooking and make it there.
            </li>
          )}
          {/^raw /i.test(recipe.name) && (
            <li>
              It&apos;s still raw. Bake pizzas, pies and dough in the oven, and
              fry meat on the griddle.
            </li>
          )}
        </ol>
      </Part>
      {!!usedIn?.length && (
        <Part title="Goes into">
          {usedIn.slice(0, 24).map((other) => (
            <Button key={other.ref} mb={0.5} onClick={() => open(other.ref)}>
              <Capital>{other.name}</Capital>
            </Button>
          ))}
          {usedIn.length > 24 && (
            <Box color="label">And {usedIn.length - 24} more dishes.</Box>
          )}
        </Part>
      )}
    </>
  );
};

const Part = ({ title, children }) => (
  <Box mb={1.5}>
    <Box bold color="label" mb={0.5}>
      {title}
    </Box>
    {children}
  </Box>
);

type ThingProps = {
  id: number;
  amount?: number;
  madeBy?: string;
  open?: (ref: string) => void;
};

/** An ingredient, tool or machine. If it has a recipe of its own, it links there. */
const Thing = ({ id, amount = 1, madeBy, open }: ThingProps) => {
  const { data } = useBackend<Data>();
  const thing = data.atom_data[id - 1];
  let howMuch = '';
  if (thing?.is_reagent) {
    howMuch = `${amount} units of `;
  } else if (amount > 1) {
    howMuch = `${amount}x `;
  }
  return (
    <Box my={0.5}>
      <Box
        inline
        verticalAlign="middle"
        mr={1}
        className={classes(['cooking32x32', `a${id}`])}
      />
      <Box inline verticalAlign="middle" mr={1}>
        {howMuch}
        {thing?.name || 'something'}
      </Box>
      {!!madeBy && !!open && (
        <Button icon="book-open" onClick={() => open(madeBy)}>
          How to make it
        </Button>
      )}
    </Box>
  );
};

const Basics = () => (
  <Section fill scrollable title="Kitchen basics">
    <NoticeBox info>
      Put your ingredients and tools next to you, open the crafting menu and
      switch it to Cooking. It only lists what you can make right there.
    </NoticeBox>
    <Part title="Dough">
      Mix flour and water in a bowl or beaker. Flatten dough with a rolling pin,
      and cut it with a knife for smaller pieces.
    </Part>
    <Part title="Oven">
      For bread, pies, cakes and pizzas. Put them on an oven tray, slide it in
      and close the door. Take them out when they smell good, not when they
      smoke.
    </Part>
    <Part title="Griddle">
      For steaks, patties, eggs and pancakes. They burn if you leave them on for
      too long.
    </Part>
    <Part title="Soup pot">
      Fill it with water or stock, add the ingredients and put it on a lit
      stove.
    </Part>
    <Part title="Microwave, processor and deep fryer">
      The microwave heats things up, the processor grinds and cuts them, and the
      deep fryer fries nearly everything you put in it.
    </Part>
    <Part title="Earning money">
      Listen to the colony radio. Now and then someone asks for a cooked meal,
      and pays whoever brings it.
    </Part>
  </Section>
);
