import { Component, signal } from '@angular/core';
import { RouterLink, RouterLinkActive, RouterOutlet } from '@angular/router';

@Component({
  imports: [RouterOutlet, RouterLink, RouterLinkActive],
  selector: 'app-root',
  styleUrl: './app.scss',
  templateUrl: './app.html',
})
export class App {
  protected readonly title = 'AgriStock Admin';

  // A demo "signed-in" admin profile — there's no real auth in this demo,
  // just enough UI to show where it would plug in later.
  protected readonly profileOpen = signal(false);
  protected readonly demoUser = { initials: 'OM', name: 'Operations Manager', email: 'ops@agristock.demo' };
}
