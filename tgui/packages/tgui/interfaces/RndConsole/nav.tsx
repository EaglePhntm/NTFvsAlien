import { ReactNode, useState } from 'react';
import { Box, Button, Icon, Stack } from 'tgui-core/components';

/** One step of the page path: an id the screen understands and the label shown in the breadcrumb. */
export type Crumb = { id: string; label: string };

/** Navigation through pages: open() goes deeper, back() and jump() come back out. */
export type Nav = {
  stack: Crumb[];
  open: (id: string, label: string) => void;
  /** Swaps the current page for another at the same depth (e.g. one tech for another). */
  replace: (id: string, label: string) => void;
  back: () => void;
  /** Goes back to the page at this depth (0 is the first page). */
  jump: (depth: number) => void;
  /** Goes straight to a path below the first page. */
  goto: (path: Crumb[]) => void;
};

export const usePageStack = (root: Crumb): Nav => {
  const [stack, setStack] = useState<Crumb[]>([root]);
  return {
    stack,
    open: (id, label) => setStack([...stack, { id, label }]),
    replace: (id, label) => setStack([...stack.slice(0, -1), { id, label }]),
    back: () => setStack(stack.length > 1 ? stack.slice(0, -1) : stack),
    jump: (depth) => setStack(stack.slice(0, depth + 1)),
    goto: (path) => setStack([stack[0], ...path]),
  };
};

/** Back button and breadcrumb, with anything extra (points, status) on the right. */
export const PageHeader = (props: { nav: Nav; right?: ReactNode }) => {
  const { nav, right } = props;
  const deep = nav.stack.length > 1;
  return (
    <Stack align="center" mb={0.5}>
      <Stack.Item>
        <Button
          compact
          icon="arrow-left"
          disabled={!deep}
          onClick={() => nav.back()}
        >
          Back
        </Button>
      </Stack.Item>
      <Stack.Item grow>
        {nav.stack.map((crumb, depth) => {
          const last = depth === nav.stack.length - 1;
          return (
            <Box inline key={depth}>
              {depth > 0 && (
                <Icon name="chevron-right" color="label" mx={0.5} />
              )}
              {last ? (
                <b>{crumb.label}</b>
              ) : (
                <Box
                  inline
                  color="label"
                  style={{ cursor: 'pointer' }}
                  onClick={() => nav.jump(depth)}
                >
                  {crumb.label}
                </Box>
              )}
            </Box>
          );
        })}
      </Stack.Item>
      {right && <Stack.Item>{right}</Stack.Item>}
    </Stack>
  );
};

/** A big button that opens a page: icon, title and one line of status. */
export const Tile = (props: {
  icon: string;
  title: string;
  detail?: string;
  detailColor?: string;
  dim?: boolean;
  onClick: () => void;
}) => (
  <Button
    onClick={props.onClick}
    color={props.dim ? 'transparent' : undefined}
    style={{
      width: '200px',
      height: '58px',
      margin: '0 6px 6px 0',
      verticalAlign: 'top',
      whiteSpace: 'normal',
    }}
  >
    <Stack align="center" fill>
      <Stack.Item>
        <Icon
          name={props.icon}
          size={1.8}
          color={props.dim ? 'label' : undefined}
        />
      </Stack.Item>
      <Stack.Item grow style={{ textAlign: 'left', lineHeight: '1.25em' }}>
        <Box bold color={props.dim ? 'label' : undefined}>
          {props.title}
        </Box>
        {props.detail && (
          <Box fontSize="0.85em" color={props.detailColor || 'label'}>
            {props.detail}
          </Box>
        )}
      </Stack.Item>
    </Stack>
  </Button>
);
