import './eris.scss';

import { Fragment, ReactNode } from 'react';
import { classes } from 'tgui-core/react';

import { Window } from '../../layouts';
import { ERIS_IMAGES } from './eris_images';

/**
 * CEV Eris's NanoUI pieces (helper.link, helper.displayBar and the window around them), for the
 * R&D screens. Styling only: see eris.scss.
 */

/** helper.link: a boxy button. `status` "selected" or "disabled"; disabled ones don't click. */
export const NanoLink = (props: {
  icon?: string;
  status?: 'selected' | 'disabled' | null;
  className?: string;
  title?: string;
  onClick?: () => void;
  children?: ReactNode;
}) => {
  const { icon, status, className, title, onClick, children } = props;
  const hasText =
    children !== undefined && children !== null && children !== '';
  return (
    <div
      unselectable="on"
      title={title}
      className={classes([
        'link',
        !status && 'linkActive',
        icon ? (hasText ? 'hasIcon' : 'onlyIcon') : 'noIcon',
        className,
        status,
      ])}
      onClick={status ? undefined : onClick}
    >
      {!!icon && <div className={`uiIcon16 icon-${icon}`} />}
      {children}
    </div>
  );
};

/**
 * Game text with <b>, <i> or <br> in it (item descriptions). Only those become elements; anything else,
 * other tags included, shows as text, so nothing in it can inject HTML.
 */
export const FormattedText = (props: { text?: string | null }) => {
  let bold = false;
  let italic = false;
  return (
    <>
      {(props.text || '').split(/(<\/?[bi]>|<br ?\/?>)/i).map((part, index) => {
        const tag = part.toLowerCase();
        if (tag === '<b>' || tag === '</b>') {
          bold = tag === '<b>';
          return null;
        }
        if (tag === '<i>' || tag === '</i>') {
          italic = tag === '<i>';
          return null;
        }
        if (/^<br ?\/?>$/.test(tag)) {
          return <br key={index} />;
        }
        let node: ReactNode = part;
        if (italic) {
          node = <i>{node}</i>;
        }
        if (bold) {
          node = <b>{node}</b>;
        }
        return <Fragment key={index}>{node}</Fragment>;
      })}
    </>
  );
};

/** helper.displayBar: a bar from `min` to `max`, with `text` on the right. */
export const DisplayBar = (props: {
  value: number;
  min?: number;
  max: number;
  color?: 'good' | 'average' | 'bad';
  text?: ReactNode;
}) => {
  const { value, min = 0, max, color, text } = props;
  const clamped = Math.min(Math.max(value, min), max);
  const percent =
    max > min ? Math.round(((clamped - min) / (max - min)) * 100) : 0;
  return (
    <div className={classes(['displayBar', color])}>
      <div
        className={classes(['displayBarFill', color])}
        style={{ width: `${percent}%` }}
      />
      <div className={classes(['displayBarText', color])}>{text}</div>
    </div>
  );
};

/** Eris's images, as the CSS variables eris.scss reads. */
const IMAGE_VARIABLES = `.theme-eris { ${Object.keys(ERIS_IMAGES)
  .map((name) => `${name}: ${ERIS_IMAGES[name]};`)
  .join(' ')} }`;

/** A NanoUI window: Eris's header bar, background and type. */
export const NanoWindow = (props: {
  title: string;
  width: number;
  height: number;
  children: ReactNode;
}) => (
  <Window
    theme="eris"
    title={props.title}
    width={props.width}
    height={props.height}
  >
    <style>{IMAGE_VARIABLES}</style>
    <Window.Content scrollable>
      <div className="NanoUI">{props.children}</div>
    </Window.Content>
  </Window>
);

/** helper.link("Back", 'arrowreturn-1-w', ..., 'fixedLeft'), on its own row. */
export const BackLink = (props: {
  onClick: () => void;
  children?: ReactNode;
}) => (
  <div className="item">
    <NanoLink
      icon="arrowreturn-1-w"
      className="fixedLeft"
      onClick={props.onClick}
    >
      Back
    </NanoLink>
    {props.children}
  </div>
);
