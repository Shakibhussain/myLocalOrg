import { LightningElement } from 'lwc';

export default class ParentComponent extends LightningElement {

  constructor() {
    super();
    console.log('1. A → constructor()');
  }

  connectedCallback() {
    console.log('2. A → connectedCallback()');
  }

  render() {
    console.log('3. A → render()');
    return super.render ? super.render() : undefined;
  }

  renderedCallback() {
    console.log('7. A → renderedCallback()');
  }

  disconnectedCallback() {
    console.log('A → disconnectedCallback()');
  }
}