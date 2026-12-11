import { Injectable } from '@angular/core';
import { ActivatedRouteSnapshot, CanActivate, Router } from '@angular/router';
import { AuthService } from './authService';

@Injectable({
  providedIn: 'root'
})
export class PermissionGuard implements CanActivate {
  constructor(private authService: AuthService, private router: Router) { }

  canActivate(route: ActivatedRouteSnapshot): boolean {
    const moduleKey = route.data['moduleKey'] as string;
    const action = (route.data['action'] as 'view' | 'create' | 'edit' | 'delete') || 'view';
    if (!moduleKey) return true;
    if (this.authService.can(moduleKey, action)) return true;
    this.router.navigate(['/dashboard/default']);
    return false;
  }
}
