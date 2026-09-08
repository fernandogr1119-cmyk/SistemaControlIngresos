// angular import
import { NgModule } from '@angular/core';
import { RouterModule, Routes } from '@angular/router';

// Project import
import { AdminComponent } from './theme/layouts/admin-layout/admin-layout.component';
import { GuestComponent } from './theme/layouts/guest/guest.component';
import { AuthGuard } from './demo/authentication/login/authGuard';

const routes: Routes = [
  {
    path: '',
    component: AdminComponent,
    children: [
      {
        path: '',
        redirectTo: '/login',
        pathMatch: 'full'
      },
      {
        path: 'dashboard/default',
        loadComponent: () => import('./demo/default/dashboard/dashboard.component').then((c) => c.DefaultComponent),
        canActivate: [AuthGuard]
      },
      {
        path: 'consult-income-page',
        loadComponent: () => import('./demo/other/consult-income-page/consult-income-page.component'),
        canActivate: [AuthGuard]
      },
      {
        path: 'create-project-page',
        loadComponent: () => import('./demo/other/create-project-page/create-project-page.component'),
        canActivate: [AuthGuard]
      },
      {
        path: 'consult-project-page',
        loadComponent: () => import('./demo/other/consult-project-page/consult-project-page.component'),
        canActivate: [AuthGuard]
      },
      {
        path: 'consult-client-page',
        loadComponent: () => import('./demo/other/consult-client-page/consult-client-page.component'),
        canActivate: [AuthGuard]
      },
      {
        path: 'consult-client-type-page',
        loadComponent: () => import('./demo/other/consult-client-type-page/consult-client-type-page.component'),
        canActivate: [AuthGuard]
      },
      {
        path: 'consult-client-page',
        loadComponent: () => import('./demo/other/consult-client-page/consult-client-page.component'),
        canActivate: [AuthGuard]
      },
      {
        path: 'consult-attendant-page',
        loadComponent: () => import('./demo/other/consult-attendant-page/consult-attendant-page.component'),
        canActivate: [AuthGuard]
      },
      {
        path: 'consult-logs',
        loadComponent: () => import('./demo/other/consult-logs/consult-logs.component'),
        canActivate: [AuthGuard]
      },
      {
        path: 'consult-typework',
        loadComponent: () => import('./demo/other/consult-typework/consult-typework.component'),
        canActivate: [AuthGuard]
      },
      {
        path: 'consult-users',
        loadComponent: () => import('./demo/other/consult-users/consult-users.component'),
        canActivate: [AuthGuard]
      },
      {
        path: 'consult-offer-page',
        loadComponent: () => import('./demo/other/consult-offer-page/consult-offer-page.component'),
        canActivate: [AuthGuard]
      },
      {
        path: 'consult-offer-type-page',
        loadComponent: () => import('./demo/other/consult-offer-type-page/consult-offer-type-page.component'),
        canActivate: [AuthGuard]
      },
      {
        path: 'consult-offer-state-page',
        loadComponent: () => import('./demo/other/consult-offer-state-page/consult-offer-state-page.component'),
        canActivate: [AuthGuard]
      },
      {
        path: 'consult-public-offer-page',
        loadComponent: () => import('./demo/other/consult-public-offer-page/consult-public-offer-page.component'),
        canActivate: [AuthGuard]
      },
      {
        path: 'consult-service-page',
        loadComponent: () => import('./demo/other/consult-service-page/consult-service-page.component'),
        canActivate: [AuthGuard]
      },
      {
        path: 'consult-bidder-page',
        loadComponent: () => import('./demo/other/consult-bidder-page/consult-bidder-page.component'),
        canActivate: [AuthGuard]
      },
      {
        path: 'offers-report-page',
        loadComponent: () => import('./demo/other/offers-report-page/offers-report-page.component'),
        canActivate: [AuthGuard]
      },

    ]
  },
  {
    path: '',
    component: GuestComponent,
    children: [
      {
        path: 'login',
        loadComponent: () => import('./demo/authentication/login/login.component')
      },
      {
        path: 'register',
        loadComponent: () => import('./demo/authentication/register/register.component')
      }
    ]
  },
  { path: '**', redirectTo: '/login' }
];

@NgModule({
  imports: [RouterModule.forRoot(routes)],
  exports: [RouterModule]
})
export class AppRoutingModule { }
