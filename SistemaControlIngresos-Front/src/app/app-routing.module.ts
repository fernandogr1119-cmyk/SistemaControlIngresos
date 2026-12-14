// angular import
import { NgModule } from '@angular/core';
import { RouterModule, Routes } from '@angular/router';

// Project import
import { AdminComponent } from './theme/layouts/admin-layout/admin-layout.component';
import { GuestComponent } from './theme/layouts/guest/guest.component';
import { AuthGuard } from './demo/authentication/login/authGuard';
import { PermissionGuard } from './demo/authentication/login/permissionGuard';

const routes: Routes = [
  {
    path: '',
    component: AdminComponent,
    children: [
      { path: '', redirectTo: '/login', pathMatch: 'full' },
      { path: 'dashboard/default', loadComponent: () => import('./demo/default/dashboard/dashboard.component').then((c) => c.DefaultComponent), canActivate: [AuthGuard, PermissionGuard], data: { moduleKey: 'dashboard', action: 'view' } },
      { path: 'consult-income-page', loadComponent: () => import('./demo/other/consult-income-page/consult-income-page.component'), canActivate: [AuthGuard, PermissionGuard], data: { moduleKey: 'distribucion_ingresos', action: 'view' } },
      { path: 'create-project-page', loadComponent: () => import('./demo/other/create-project-page/create-project-page.component'), canActivate: [AuthGuard, PermissionGuard], data: { moduleKey: 'proyectos', action: 'view' } },
      { path: 'consult-project-page', loadComponent: () => import('./demo/other/consult-project-page/consult-project-page.component'), canActivate: [AuthGuard, PermissionGuard], data: { moduleKey: 'transacciones_ingresos', action: 'view' } },
      { path: 'consult-client-page', loadComponent: () => import('./demo/other/consult-client-page/consult-client-page.component'), canActivate: [AuthGuard, PermissionGuard], data: { moduleKey: 'clientes', action: 'view' } },
      { path: 'consult-client-type-page', loadComponent: () => import('./demo/other/consult-client-type-page/consult-client-type-page.component'), canActivate: [AuthGuard, PermissionGuard], data: { moduleKey: 'tipos_cliente', action: 'view' } },
      { path: 'consult-attendant-page', loadComponent: () => import('./demo/other/consult-attendant-page/consult-attendant-page.component'), canActivate: [AuthGuard, PermissionGuard], data: { moduleKey: 'personal_proyecto', action: 'view' } },
      { path: 'consult-logs', loadComponent: () => import('./demo/other/consult-logs/consult-logs.component'), canActivate: [AuthGuard, PermissionGuard], data: { moduleKey: 'bitacora', action: 'view' } },
      { path: 'consult-typework', loadComponent: () => import('./demo/other/consult-typework/consult-typework.component'), canActivate: [AuthGuard, PermissionGuard], data: { moduleKey: 'tipos_trabajo', action: 'view' } },
      { path: 'change-password', loadComponent: () => import('./demo/other/change-password/change-password.component'), canActivate: [AuthGuard] },
      { path: 'consult-users', loadComponent: () => import('./demo/other/consult-users/consult-users.component'), canActivate: [AuthGuard, PermissionGuard], data: { moduleKey: 'usuarios_roles', action: 'view' } },
      { path: 'consult-offer-page', loadComponent: () => import('./demo/other/consult-offer-page/consult-offer-page.component'), canActivate: [AuthGuard, PermissionGuard], data: { moduleKey: 'ofertas', action: 'view' } },
      { path: 'consult-offer-type-page', loadComponent: () => import('./demo/other/consult-offer-type-page/consult-offer-type-page.component'), canActivate: [AuthGuard, PermissionGuard], data: { moduleKey: 'tipos_oferta', action: 'view' } },
      { path: 'consult-offer-state-page', loadComponent: () => import('./demo/other/consult-offer-state-page/consult-offer-state-page.component'), canActivate: [AuthGuard, PermissionGuard], data: { moduleKey: 'estados_oferta', action: 'view' } },
      { path: 'consult-public-offer-page', loadComponent: () => import('./demo/other/consult-public-offer-page/consult-public-offer-page.component'), canActivate: [AuthGuard, PermissionGuard], data: { moduleKey: 'concursos_publicos', action: 'view' } },
      { path: 'consult-service-page', loadComponent: () => import('./demo/other/consult-service-page/consult-service-page.component'), canActivate: [AuthGuard, PermissionGuard], data: { moduleKey: 'servicios', action: 'view' } },
      { path: 'consult-bidder-page', loadComponent: () => import('./demo/other/consult-bidder-page/consult-bidder-page.component'), canActivate: [AuthGuard, PermissionGuard], data: { moduleKey: 'competidores', action: 'view' } },
      { path: 'consult-socio-page', loadComponent: () => import('./demo/other/consult-socio-page/consult-socio-page.component'), canActivate: [AuthGuard, PermissionGuard], data: { moduleKey: 'socios', action: 'view' } },
      { path: 'offers-report-page', loadComponent: () => import('./demo/other/offers-report-page/offers-report-page.component'), canActivate: [AuthGuard, PermissionGuard], data: { moduleKey: 'reportes_ofertas', action: 'view' } },
    ]
  },
  {
    path: '',
    component: GuestComponent,
    children: [
      { path: 'login', loadComponent: () => import('./demo/authentication/login/login.component') },
      { path: 'register', loadComponent: () => import('./demo/authentication/register/register.component') }
    ]
  },
  { path: '**', redirectTo: '/login' }
];

@NgModule({
  imports: [RouterModule.forRoot(routes)],
  exports: [RouterModule]
})
export class AppRoutingModule { }
