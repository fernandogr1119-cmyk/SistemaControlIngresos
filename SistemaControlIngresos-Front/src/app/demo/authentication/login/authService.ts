import { Injectable } from '@angular/core';

export interface ModulePermission {
  module_key: string;
  can_view: boolean;
  can_create: boolean;
  can_edit: boolean;
  can_delete: boolean;
}

@Injectable({
  providedIn: 'root'
})
export class AuthService {
  private isAuthenticated = false;

  constructor() { }

  login(job: string, email: string, role: string, permissions: any[] = [], token: string = '') {
    this.isAuthenticated = true;
    localStorage.setItem('isAuthenticated', 'true');
    localStorage.setItem('job', job || '');
    localStorage.setItem('email', email || '');
    localStorage.setItem('role', role || '');
    if (token) localStorage.setItem('token', token);
    this.setPermissions(permissions, role || '');
  }

  setPermissions(permissions: any[], role: string = '') {
    const mapped: ModulePermission[] = (permissions || []).map((p: any) => ({
      module_key: p.module_key ?? p.MODULE_KEY ?? p.moduleKey,
      can_view: !!Number(p.can_view ?? p.CAN_VIEW ?? p.canView),
      can_create: !!Number(p.can_create ?? p.CAN_CREATE ?? p.canCreate),
      can_edit: !!Number(p.can_edit ?? p.CAN_EDIT ?? p.canEdit),
      can_delete: !!Number(p.can_delete ?? p.CAN_DELETE ?? p.canDelete)
    }));
    // Fallback for existing sessions / before permissions are configured
    if (mapped.length === 0 && role) {
      localStorage.setItem('permissions', JSON.stringify(this.defaultPermissions(role)));
    } else {
      localStorage.setItem('permissions', JSON.stringify(mapped));
    }
  }

  getPermissions(): ModulePermission[] {
    try {
      const raw = localStorage.getItem('permissions');
      if (raw) return JSON.parse(raw);
    } catch { }
    const role = this.getRole();
    return role ? this.defaultPermissions(role) : [];
  }

  can(moduleKey: string, action: 'view' | 'create' | 'edit' | 'delete'): boolean {
    const role = this.getRole();
    // Admin always allowed (safety net while configuring)
    if (role === 'Administrador') return true;
    const perms = this.getPermissions();
    const p = perms.find(x => x.module_key === moduleKey);
    if (!p) {
      // Backward-compatible fallback when permissions not configured yet
      if (role === 'Supervisor') return action !== 'delete' ? true : false;
      if (role === 'Consultor') return action === 'view';
      return false;
    }
    switch (action) {
      case 'view': return p.can_view;
      case 'create': return p.can_create;
      case 'edit': return p.can_edit;
      case 'delete': return p.can_delete;
      default: return false;
    }
  }

  private defaultPermissions(role: string): ModulePermission[] {
    const adminOnly = ['usuarios_roles', 'bitacora'];
    const allModules = ['dashboard','distribucion_ingresos','transacciones_ingresos','proyectos','clientes','tipos_cliente','personal_proyecto','tipos_trabajo','ofertas','concursos_publicos','tipos_oferta','estados_oferta','servicios','competidores','socios','reportes_ofertas','usuarios_roles','bitacora'];
    return allModules.map(module_key => {
      if (role === 'Administrador') return { module_key, can_view: true, can_create: true, can_edit: true, can_delete: true };
      if (role === 'Supervisor') {
        const isAdminModule = adminOnly.includes(module_key);
        return { module_key, can_view: !isAdminModule || module_key === 'dashboard', can_create: !isAdminModule, can_edit: !isAdminModule, can_delete: false };
      }
      // Consultor
      return { module_key, can_view: !adminOnly.includes(module_key), can_create: false, can_edit: false, can_delete: false };
    });
  }

  logout() {
    this.isAuthenticated = false;
    localStorage.removeItem('isAuthenticated');
    localStorage.removeItem('job');
    localStorage.removeItem('email');
    localStorage.removeItem('role');
    localStorage.removeItem('permissions');
    localStorage.removeItem('token');
  }

  getToken(): string {
    return localStorage.getItem('token') || '';
  }

  getJob(): string {
    return localStorage.getItem('job') || '';
  }

  getRole(): string {
    return localStorage.getItem('role') || '';
  }

  getEmail(): string {
    return localStorage.getItem('email') || '';
  }

  isLoggedIn(): boolean {
    const hasSession = !!localStorage.getItem('isAuthenticated');
    const hasToken = !!localStorage.getItem('token');
    if (!hasSession || !hasToken) {
      this.isAuthenticated = false;
      if (hasSession && !hasToken) {
        // Sesiones anteriores sin token: obligar a iniciar sesión de nuevo.
        this.logout();
      }
      return false;
    }
    this.isAuthenticated = true;
    return true;
  }
}
