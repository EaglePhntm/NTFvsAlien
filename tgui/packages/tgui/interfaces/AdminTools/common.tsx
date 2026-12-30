import { useEffect, useState } from 'react';
import { Box, Button } from 'tgui-core/components';
import { decodeHtmlEntities } from 'tgui-core/string';

import { useBackend } from '../../backend';
import {
  getWindowPosition,
  getWindowSize,
  setWindowPosition,
} from '../../drag';

export type Place = {
  area?: string;
  x?: number;
  y?: number;
  z?: number;
};

export type AdminWindowData = {
  clock: number;
  ban_mode: boolean;
  rights: {
    ban: boolean;
    fun: boolean;
    subtle: boolean;
    debug: boolean;
    logs: boolean;
    permissions: boolean;
    varedit: boolean;
  };
};

export const MUTED = '#9a9a9a';
/** Matches the "critical" status color. Always shown with an icon or words. */
export const DANGER = '#ff6b6b';
export const WARNING = '#f0b545';
export const GOOD = '#5cc46a';

/** Names can have characters that BYOND stored as HTML. */
export const plain = (text?: string | null) =>
  text ? decodeHtmlEntities(text) : '';

/** 75 => "1m 15s", 4000 => "1h 6m" */
export const duration = (seconds: number) => {
  const s = Math.max(0, Math.round(seconds));
  if (s < 60) {
    return `${s}s`;
  }
  if (s < 3600) {
    const rest = s % 60;
    return `${Math.floor(s / 60)}m${rest && s < 600 ? ` ${rest}s` : ''}`;
  }
  return `${Math.floor(s / 3600)}h ${Math.floor((s % 3600) / 60)}m`;
};

/** The time of day `ago` seconds before `clock`, as the log files write it. */
export const clockTime = (clock: number, ago: number) => {
  const s = (((clock - ago) % 86400) + 86400) % 86400;
  return [s / 3600, (s % 3600) / 60, s % 60]
    .map((part) => String(Math.floor(part)).padStart(2, '0'))
    .join(':');
};

export const stateColor = (state?: string | null) =>
  state === 'Alive'
    ? GOOD
    : state === "Cryo'd" || state === 'In hypersleep'
      ? '#84caff'
      : state === 'Unconscious'
        ? WARNING
        : DANGER;

type JumpProps = {
  place?: Place | null;
  /** Leave out the area's name. */
  short?: boolean;
  label?: string;
};

/** A place that takes you there when clicked. */
export const PlaceButton = (props: JumpProps) => {
  const { act } = useBackend();
  const { place, short } = props;
  if (!place?.z) {
    return (
      <Box inline color={MUTED}>
        nowhere
      </Box>
    );
  }
  const { area, x, y, z } = place;
  return (
    <Button
      icon="location-dot"
      tooltip={`Go here as a ghost (${x}, ${y}, ${z})`}
      onClick={() => act('jump_to_place', { x, y, z })}
    >
      {props.label || (short ? 'Jump here' : plain(area) || 'Unknown area')}
    </Button>
  );
};

type ConnectionProps = {
  connected?: boolean;
  disconnected_ago?: number | null;
  idle?: number | null;
};

export const Connection = (props: ConnectionProps) => {
  const { connected, disconnected_ago, idle } = props;
  if (!connected) {
    return (
      <Box inline color={DANGER}>
        ○ Disconnected
        {typeof disconnected_ago === 'number' &&
          ` ${duration(disconnected_ago)} ago`}
      </Box>
    );
  }
  if (idle) {
    return (
      <Box inline color={WARNING}>
        ● Idle {duration(idle)}
      </Box>
    );
  }
  return (
    <Box inline color={GOOD}>
      ● Connected
    </Box>
  );
};

export const useAdminSize = () => {
  const [size, setSize] = useState(() => ({
    width: window.innerWidth,
    height: window.innerHeight,
  }));
  useEffect(() => {
    const resize = () =>
      setSize({ width: window.innerWidth, height: window.innerHeight });
    window.addEventListener('resize', resize);
    return () => window.removeEventListener('resize', resize);
  }, []);
  return size;
};

type Geometry = { size: [number, number]; pos: [number, number] };

export const AdminWindowControls = () => {
  const [previous, setPrevious] = useState<Geometry>();
  const [rolled, setRolled] = useState(false);
  const resize = (width: number, height: number) =>
    Byond.winset(Byond.windowId, {
      size: Math.round(width) + 'x' + Math.round(height),
    });
  const restore = () => {
    if (!previous) return;
    resize(...previous.size);
    setWindowPosition(previous.pos);
    setPrevious(undefined);
    setRolled(false);
  };
  const changeSize = (small: boolean) => {
    if ((small && rolled) || (!small && previous)) {
      restore();
      return;
    }
    if (!previous) {
      setPrevious({ size: getWindowSize(), pos: getWindowPosition() });
    }
    const scale = window.devicePixelRatio || 1;
    if (small) {
      resize(285 * scale, 34 * scale);
      setRolled(true);
    } else {
      setWindowPosition([0, 0]);
      resize(
        window.screen.availWidth * scale,
        window.screen.availHeight * scale,
      );
    }
  };
  return (
    <>
      {!rolled && (
        <Button
          icon="window-minimize"
          tooltip="Minimize to title bar"
          onClick={() => changeSize(true)}
        />
      )}
      <Button
        icon={previous ? 'window-restore' : 'window-maximize'}
        tooltip={previous ? 'Restore size and position' : 'Maximize'}
        onClick={() => changeSize(false)}
      />
    </>
  );
};

export const BanMode = () => {
  const { act, data } = useBackend<AdminWindowData>();
  if (!data.rights.ban) return null;
  return (
    <Button
      icon="gavel"
      color={data.ban_mode ? 'bad' : undefined}
      tooltip="Skip final kick and ban confirmations for five minutes, including lobby kicks"
      onClick={() => act('ban_mode')}
    >
      {data.ban_mode ? 'Ban mode ON' : 'Ban mode'}
    </Button>
  );
};
