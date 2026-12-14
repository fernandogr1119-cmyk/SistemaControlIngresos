import { Component } from '@angular/core';

import { LoginService } from 'src/app/services/login-service/login.service';

// project import
import { SharedModule } from 'src/app/theme/shared/shared.module';
import { FormBuilder, FormGroup, ReactiveFormsModule, Validators } from '@angular/forms';

import { NzTableModule, NzTableComponent, NzFilterTriggerComponent } from 'ng-zorro-antd/table';
import { NzDropDownModule } from 'ng-zorro-antd/dropdown';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzSwitchModule } from 'ng-zorro-antd/switch';

import { FormsModule } from '@angular/forms';
import { NzFormModule } from 'ng-zorro-antd/form';
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { NzTimePickerModule } from 'ng-zorro-antd/time-picker';
import { NzInputNumberModule } from 'ng-zorro-antd/input-number';
import { NzSelectModule } from 'ng-zorro-antd/select';
import Swal from 'sweetalert2';
import { AuthService } from '../../authentication/login/authService';
import { LogService } from 'src/app/services/logs-service/log.service';
import { RolePermissionService } from 'src/app/services/role-permission-service/role-permission.service';

interface DataItem {
  id: string,
  email: string;
  status: string;
}

interface RolePermissionRow {
  id_role: number;
  role_name: string;
  id_module: number;
  module_key: string;
  module_name: string;
  route: string;
  sort_order: number;
  can_view: number | boolean;
  can_create: number | boolean;
  can_edit: number | boolean;
  can_delete: number | boolean;
}

@Component({
  selector: 'app-consult-users',
  standalone: true,
  imports: [SharedModule, NzTableComponent, NzFilterTriggerComponent, NzDropDownModule,
    NzTableModule, NzIconModule, NzButtonModule, NzInputModule, NzSwitchModule
    , FormsModule, NzFormModule, NzDatePickerModule, NzTimePickerModule, NzInputNumberModule,
    NzSelectModule, ReactiveFormsModule],
  templateUrl: './consult-users.html',
  styleUrls: ['./consult-users.component.scss']
})
export default class ConsultUsersComponent {

  //LIST FOR ATTENDANTS -- REMEMBER CALL THE SERVICE ON THE CSTR
  listOfData: any[] = [];
  listOfDisplayData = [...this.listOfData];

  roles = [
    { label: 'Administrador', value: 'Administrador' },
    { label: 'Supervisor', value: 'Supervisor' },
    { label: 'Consultor', value: 'Consultor' }
  ];
  user = ''

  // Permissions matrix
  roleOptions: any[] = [];
  selectedRoleName = 'Administrador';
  selectedRoleId: number | null = null;
  permissionRows: RolePermissionRow[] = [];
  loadingPermissions = false;
  moduleKey = 'usuarios_roles';

  // Estos módulos son solo para Administrador y no se muestran en la matriz de permisos.
  private readonly adminOnlyModules = ['usuarios_roles', 'bitacora'];

  //CONSTRUCTOR
  constructor(private authService: AuthService, private fb: FormBuilder,
    private service: LoginService,
    private logService: LogService,
    private rolePermissionService: RolePermissionService) {
    this.clientTypeForm = this.fb.group({
      email: ['', [Validators.required]],
      password: ['', [Validators.required]],
      puesto: ['', [Validators.required, Validators.pattern('^[a-zA-Z\\s]+$')]],
      rol: ['', [Validators.required]]
    });
    this.service.getAllUsers().subscribe(listOfData => {
      this.listOfData = listOfData;
      this.listOfDisplayData = [...this.listOfData];
    });
    this.user = this.authService.getEmail();
    this.loadRoles();
  }

  can(action: 'view' | 'create' | 'edit' | 'delete'): boolean {
    return this.authService.can(this.moduleKey, action);
  }

  loadRoles(): void {
    this.rolePermissionService.getRoles().subscribe({
      next: (roles) => {
        this.roleOptions = (roles || []).map((r: any) => ({ label: r.name, value: r.name, id_role: r.id_role }));
        if (this.roleOptions.length > 0) {
          // keep hardcoded fallback in sync for user form
          this.roles = this.roleOptions.map(r => ({ label: r.label, value: r.value }));
          const exists = this.roleOptions.find(r => r.value === this.selectedRoleName);
          this.selectedRoleName = exists ? exists.value : this.roleOptions[0].value;
        }
        this.loadPermissions();
      },
      error: () => {
        this.roleOptions = this.roles.map(r => ({ ...r, id_role: null }));
        this.loadPermissions();
      }
    });
  }

  loadPermissions(): void {
    this.loadingPermissions = true;
    this.rolePermissionService.getRolePermissions(this.selectedRoleName).subscribe({
      next: (rows) => {
        this.permissionRows = (rows || [])
          .filter((r: any) => !this.adminOnlyModules.includes(r.module_key ?? r.MODULE_KEY))
          .map((r: any) => ({
            id_role: Number(r.id_role ?? r.ID_ROLE),
            role_name: r.role_name ?? r.ROLE_NAME ?? this.selectedRoleName,
            id_module: Number(r.id_module ?? r.ID_MODULE),
            module_key: r.module_key ?? r.MODULE_KEY,
            module_name: r.module_name ?? r.MODULE_NAME,
            route: r.route ?? r.ROUTE,
            sort_order: Number(r.sort_order ?? r.SORT_ORDER ?? 0),
            can_view: !!Number(r.can_view ?? r.CAN_VIEW),
            can_create: !!Number(r.can_create ?? r.CAN_CREATE),
            can_edit: !!Number(r.can_edit ?? r.CAN_EDIT),
            can_delete: !!Number(r.can_delete ?? r.CAN_DELETE)
          }));
        if (this.permissionRows.length > 0) {
          this.selectedRoleId = this.permissionRows[0].id_role;
        }
        this.loadingPermissions = false;
      },
      error: () => {
        this.permissionRows = [];
        this.loadingPermissions = false;
      }
    });
  }

  onRoleChange(roleName: string): void {
    this.selectedRoleName = roleName;
    this.loadPermissions();
  }

  togglePermission(row: RolePermissionRow, field: 'can_view' | 'can_create' | 'can_edit' | 'can_delete', checked: boolean): void {
    (row as any)[field] = checked;
    // If view is removed, remove other actions
    if (field === 'can_view' && !checked) {
      row.can_create = false;
      row.can_edit = false;
      row.can_delete = false;
    }
    // If any action is granted, ensure view is granted
    if (field !== 'can_view' && checked) {
      row.can_view = true;
    }
  }

  savePermissions(): void {
    if (!this.can('edit')) return;
    if (!this.permissionRows.length) return;
    const payload = this.permissionRows.map(r => ({
      id_role: r.id_role,
      id_module: r.id_module,
      can_view: r.can_view ? 1 : 0,
      can_create: r.can_create ? 1 : 0,
      can_edit: r.can_edit ? 1 : 0,
      can_delete: r.can_delete ? 1 : 0
    }));

    this.rolePermissionService.saveRolePermissions(payload).subscribe({
      next: (res) => {
        if (res?.result === true) {
          Swal.fire({ position: 'center', icon: 'success', title: 'Permisos guardados', showConfirmButton: false, timer: 1500 });
          const today: Date = new Date();
          this.logService.insertLogsAsync({ description: 'Actualizar permisos del rol: ' + this.selectedRoleName, user: this.user, date: today.toISOString() }).subscribe(() => {});

          // If editing current user's role, refresh local permissions
          const currentRole = this.authService.getRole();
          if (currentRole === this.selectedRoleName) {
            const mapped = this.permissionRows.map(r => ({
              module_key: r.module_key,
              can_view: r.can_view ? 1 : 0,
              can_create: r.can_create ? 1 : 0,
              can_edit: r.can_edit ? 1 : 0,
              can_delete: r.can_delete ? 1 : 0
            }));
            this.authService.setPermissions(mapped, currentRole);
          }
        } else {
          Swal.fire({ icon: 'error', title: 'No se pudieron guardar los permisos' });
        }
      },
      error: () => Swal.fire({ icon: 'error', title: 'Error al guardar permisos' })
    });
  }

  //FORM
  clientTypeForm: FormGroup;

  onSubmit(): void {
    if (!this.can('create')) return;
    if (this.clientTypeForm.valid) {

      this.service.insertUserAsync({
        email: this.clientTypeForm.value.email,
        password: this.clientTypeForm.value.password, job: this.clientTypeForm.value.puesto,
        rol: this.clientTypeForm.value.rol, status: ""
      }).subscribe(message => {
        if (message.result == true) {
          Swal.fire({
            position: "center",
            icon: "success",
            title: "¡Registro completo!",
            showConfirmButton: false,
            timer: 1500
          });
          const today: Date = new Date();
          this.logService.insertLogsAsync({
            description: "Agregar Usuario:" + this.clientTypeForm.value.email,
            user: this.user,
            date: today.toISOString()
          }).subscribe(message => { });
          this.service.getAllUsers().subscribe(listOfData => {
            this.listOfData = listOfData;
            this.listOfDisplayData = [...this.listOfData];
          });
          this.clientTypeForm.reset();
        }
        if (message.result == false) {
          Swal.fire({
            position: "center",
            icon: "error",
            title: "Por favor, complete el campo de nombre correctamente.",
            showConfirmButton: false,
            timer: 1500
          });
        }
      });

    } else {
      Swal.fire({
        position: "center",
        icon: "error",
        title: "Por favor, complete el campo de nombre correctamente.",
        showConfirmButton: false,
        timer: 1500
      });
    }
  }

  onClear(): void {
    this.clientTypeForm.reset();
  }

  //EDIT NAME
  async editClientType(id_user: string): Promise<void> {
    if (!this.can('edit')) return;
    const item = this.listOfData.find(item => item.id_user === id_user);

    const rolOptions = this.roles.map(role =>
      `<option value="${role.value}" ${role.value === item.rol ? 'selected' : ''}>${role.label}</option>`
    ).join('');

    Swal.fire({
      title: 'Modificar Datos',
      html:
        `<input id="swal-input1" class="swal2-input" value="${item.email}" placeholder="Email">` +
        `<input id="swal-input2" type="password" class="swal2-input" value="${item.password}" placeholder="Contraseña">` +
        `<input id="swal-input3" class="swal2-input" value="${item.job}" placeholder="Puesto">` +
        `<select id="swal-input4" class="swal2-input">${rolOptions}</select>`,
      focusConfirm: false,
      showCancelButton: true,
      confirmButtonText: 'ACEPTAR',
      cancelButtonText: 'CANCELAR',
      preConfirm: () => {
        return {
          email: (document.getElementById('swal-input1') as HTMLInputElement).value,
          password: (document.getElementById('swal-input2') as HTMLInputElement).value,
          job: (document.getElementById('swal-input3') as HTMLInputElement).value,
          roles: (document.getElementById('swal-input4') as HTMLInputElement).value,
        };
      }
    }).then((result) => {
      if (result.isConfirmed) {
        this.service.updateUserAsync({
          id_user: item.id_user, email: result.value.email, password: result.value.password,
          job: result.value.job, rol: result.value.roles, status: item.status
        }).subscribe(
          message => {
            if (message.result == true) {
              Swal.fire({
                icon: 'success',
                title: 'Modificación exitosa',
                text: 'El registro ha sido actualizado!',
                showConfirmButton: false,
                timer: 1500
              });
              const today: Date = new Date();
              this.logService.insertLogsAsync({
                description: "Modificar Usuario:" + result.value.email,
                user: this.user,
                date: today.toISOString()
              }).subscribe(message => { });
              this.service.getAllUsers().subscribe(listOfData => {
                this.listOfData = listOfData;
                this.listOfDisplayData = [...this.listOfData];
              });
            }
            if (message.result == false) {
              Swal.fire({
                position: "center",
                icon: "error",
                title: "Por favor, complete el campo de nombre correctamente.",
                showConfirmButton: false,
                timer: 1500
              });
            }
          });
      }
    });
  }

  //SEARCH BY NAME
  searchValue = '';
  visible = false;

  reset(): void {
    this.searchValue = '';
    this.search();
  }

  search(): void {
    this.visible = false;
    this.listOfDisplayData = this.listOfData.filter((item: DataItem) => item.email.indexOf(this.searchValue) !== -1);
  }

  //TOGGLE ATTENDANT STATUS
  toggleAttendantStatusButton(id: string, status: string, name: string): void {
    if (!this.can('edit')) return;

    if (status == "Active") {
      Swal.fire({
        title: "¿Desea deshabilitar este Usuario?",
        icon: "warning",
        showCancelButton: true,
        confirmButtonColor: "#3085d6",
        cancelButtonColor: "#d33",
        confirmButtonText: "ACEPTAR",
        cancelButtonText: "CANCELAR"
      }).then((result) => {
        if (result.isConfirmed) {
          Swal.fire({
            position: "center",
            icon: "success",
            title: "Usuario deshabilitado",
            showConfirmButton: false,
            timer: 1500
          });
          //Change Toggle Attendant Status
          this.toggleClientTypeStatus(id, name, "Deshabilitar");
        }
      });
    }
    if (status == "Disabled") {
      Swal.fire({
        title: "¿Desea habilitar este Usuario?",
        icon: "warning",
        showCancelButton: true,
        confirmButtonColor: "#3085d6",
        cancelButtonColor: "#d33",
        confirmButtonText: "ACEPTAR",
        cancelButtonText: "CANCELAR"
      }).then((result) => {
        if (result.isConfirmed) {
          Swal.fire({
            position: "center",
            icon: "success",
            title: "Usuario Habilitado",
            showConfirmButton: false,
            timer: 1500
          });
          //Change Toggle Attendant Status
          this.toggleClientTypeStatus(id, name, "Habilitar");
        }
      });
    }
    this.service.getAllUsers().subscribe(listOfData => {
      this.listOfData = listOfData;
      this.listOfDisplayData = [...this.listOfData];
    });
  }

  // Connection to Service API
  toggleClientTypeStatus(id: string, name: string, type): void {
    this.service.toggleUserStatusAsync({
      id_user: id, name: "", status: "",
      email: "", job: "", rol: "", password: ""
    }).subscribe(
      message => {
        if (message.result == true) {
          const today: Date = new Date();
          this.logService.insertLogsAsync({
            description: type + " Usuario:" + name,
            user: this.user,
            date: today.toISOString()
          }).subscribe(message => { });
        }
        if (message.result == false) {
          Swal.fire({
            position: "center",
            icon: "error",
            title: "Ha ocurrido un error.",
            showConfirmButton: false,
            timer: 1500
          });
        }
        this.service.getAllUsers().subscribe(listOfData => {
          this.listOfData = listOfData;
          this.listOfDisplayData = [...this.listOfData];
        });
      });
  }

  beforeConfirm(): Promise<boolean> {
    return new Promise(resolve => {
      setTimeout(() => {
        resolve(true);
      }, 3000);
    });
  }

}
