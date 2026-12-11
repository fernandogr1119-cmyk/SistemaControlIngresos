import { Component } from '@angular/core';
import { FormBuilder, FormGroup, ReactiveFormsModule, Validators } from '@angular/forms';
import { FormsModule } from '@angular/forms';
import { SharedModule } from 'src/app/theme/shared/shared.module';
import Swal from 'sweetalert2';

import { NzTableModule, NzTableComponent } from 'ng-zorro-antd/table';
import { NzDropDownModule } from 'ng-zorro-antd/dropdown';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzSwitchModule } from 'ng-zorro-antd/switch';
import { NzFormModule } from 'ng-zorro-antd/form';

import { AuthService } from '../../authentication/login/authService';
import { LogService } from 'src/app/services/logs-service/log.service';
import { SocioService } from 'src/app/services/socio-service/socio.service';

@Component({
  selector: 'app-consult-socio-page',
  standalone: true,
  imports: [SharedModule, NzTableComponent, NzDropDownModule,
    NzTableModule, NzIconModule, NzButtonModule, NzInputModule, NzSwitchModule,
    FormsModule, NzFormModule, ReactiveFormsModule],
  templateUrl: './consult-socio-page.html',
  styleUrls: ['./consult-socio-page.component.scss']
})
export default class ConsultSocioPageComponent {
  listOfData: any[] = [];
  listOfDisplayData = [...this.listOfData];
  user = '';
  moduleKey = 'socios';

  form: FormGroup;

  constructor(
    private fb: FormBuilder,
    private authService: AuthService,
    private logService: LogService,
    private socioService: SocioService
  ) {
    this.form = this.fb.group({
      name: ['', [Validators.required, Validators.pattern("^[a-zA-ZáéíóúÁÉÍÓÚñÑ\\s.]+$")]]
    });

    this.user = this.authService.getEmail();
    this.load();
  }

  can(action: 'view' | 'create' | 'edit' | 'delete'): boolean {
    return this.authService.can(this.moduleKey, action);
  }

  load(): void {
    this.socioService.getAllSocios().subscribe(list => {
      this.listOfData = list || [];
      this.listOfDisplayData = [...this.listOfData];
    });
  }

  onSubmit(): void {
    if (!this.can('create')) return;
    if (this.form.invalid) {
      Swal.fire({ position: 'center', icon: 'error', title: 'Nombre inválido', showConfirmButton: false, timer: 1500 });
      return;
    }

    this.socioService.insertSocioAsync({ name: this.form.value.name }).subscribe((message) => {
      if (message && message.result === true) {
        Swal.fire({ position: 'center', icon: 'success', title: 'Socio registrado', showConfirmButton: false, timer: 1500 });
        this.logService.insertLogsAsync({
          description: 'Agregar Socio: ' + this.form.value.name,
          user: this.user,
          date: new Date().toISOString()
        }).subscribe(() => {});
        this.load();
        this.form.reset();
      }
    });
  }

  async edit(item: any): Promise<void> {
    if (!this.can('edit')) return;
    Swal.fire({
      title: 'Modificar socio (firma)',
      html: `<input id="swal-name" class="swal2-input" value="${item.name ?? ''}" placeholder="Nombre del socio">`,
      focusConfirm: false,
      showCancelButton: true,
      confirmButtonText: 'ACEPTAR',
      cancelButtonText: 'CANCELAR',
      preConfirm: () => ({
        name: (document.getElementById('swal-name') as HTMLInputElement).value
      })
    }).then((result) => {
      if (!result.isConfirmed || !result.value) return;

      this.socioService.updateSocioAsync({ id_socio: item.id_socio, name: result.value.name }).subscribe((message) => {
        if (message && message.result === true) {
          Swal.fire({ icon: 'success', title: 'Actualización exitosa', showConfirmButton: false, timer: 1500 });
          this.logService.insertLogsAsync({ description: 'Modificar Socio: ' + result.value.name, user: this.user, date: new Date().toISOString() }).subscribe(() => {});
          this.load();
        }
      });
    });
  }

  toggleStatus(id: number, status: string, name: string): void {
    if (!this.can('edit')) return;
    const enabling = status !== 'Active';
    Swal.fire({
      title: enabling ? '¿Desea habilitar este socio?' : '¿Desea deshabilitar este socio?',
      icon: 'warning',
      showCancelButton: true,
      confirmButtonColor: '#3085d6',
      cancelButtonColor: '#d33',
      confirmButtonText: 'ACEPTAR',
      cancelButtonText: 'CANCELAR'
    }).then((result) => {
      if (result.isConfirmed) {
        this.socioService.toggleSocioStatus(id).subscribe(message => {
          if (message && message.result == true) {
            Swal.fire({ position: 'center', icon: 'success', title: enabling ? 'Socio habilitado' : 'Socio deshabilitado', showConfirmButton: false, timer: 1500 });
            const today: Date = new Date();
            this.logService.insertLogsAsync({ description: (enabling ? 'Habilitar' : 'Deshabilitar') + ' Socio:' + name, user: this.user, date: today.toISOString() }).subscribe(() => {});
          }
          this.load();
        });
      }
    });
  }

  searchValue = '';
  visible = false;
  reset(): void { this.searchValue = ''; this.search(); }
  search(): void {
    this.visible = false;
    this.listOfDisplayData = this.listOfData.filter((item: any) => (item.name ?? '').toLowerCase().includes(this.searchValue.toLowerCase()));
  }
}
