export type Loadout = {
  name: string;
  job: string;
};

export type LoadoutItemData = {
  loadout: Loadout;
};

export type LoadoutListData = {
  loadout_list: Loadout[];
};

export type LoadoutTabData = {
  job: string;
  setJob: any;
};

export type AllLoadoutData = {
  index: number;
  job: string;
  name: string;
  save_key?: string;
  unlisted: boolean;
};

export type LoadoutManagerData = {
  loadout_list: Loadout[];
  all_loadout_data: AllLoadoutData[];
  vendor_categories: any;
  ui_theme: string;
};

export type NameInputModalData = {
  label: string;
  button_text: string;
  onSubmit: Function;
  onBack: Function;
};
