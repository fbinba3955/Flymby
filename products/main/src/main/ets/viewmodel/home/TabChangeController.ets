import HomeTabsComponent from '../../pages/home/component/HomeTabsComponent'

export class TabChangeController {
  item: HomeTabsComponent | null = null;

  setItem(item: HomeTabsComponent) {
    this.item = item;
  }
}