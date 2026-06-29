import { LightningElement } from 'lwc';

export default class ChildComponent extends LightningElement {

  constructor() {
    super();
    console.log('4. B → constructor()');
  }

  connectedCallback() {
    console.log('5. B → connectedCallback()');
  }

  render() {
    console.log('6. B → render()');
    return super.render ? super.render() : undefined;
  }

  renderedCallback() {
    console.log('6. B → renderedCallback()');
  }

  disconnectedCallback() {
    console.log('B → disconnectedCallback()');
  }
}