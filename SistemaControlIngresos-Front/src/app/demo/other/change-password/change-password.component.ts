// angular import
import { Component } from '@angular/core';
import { FormBuilder, FormGroup, ReactiveFormsModule, Validators } from '@angular/forms';

import { SharedModule } from 'src/app/theme/shared/shared.module';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzFormModule } from 'ng-zorro-antd/form';
import { NzInputModule } from 'ng-zorro-antd/input';
import Swal from 'sweetalert2';

import { AuthService } from '../../authentication/login/authService';
import { LoginService } from 'src/app/services/login-service/login.service';
import { LogService } from 'src/app/services/logs-service/log.service';

@Component({
  selector: 'app-change-password',
  standalone: true,
  imports: [SharedModule, ReactiveFormsModule, NzFormModule, NzInputModule, NzButtonModule],
  templateUrl: './change-password.component.html',
  styleUrls: ['./change-password.component.scss']
})
export default class ChangePasswordComponent {
  passwordForm: FormGroup;
  email = '';
  loading = false;

  constructor(
    private fb: FormBuilder,
    private service: LoginService,
    private authService: AuthService,
    private logService: LogService
  ) {
    this.email = this.authService.getEmail();
    this.passwordForm = this.fb.group({
      currentPassword: ['', [Validators.required]],
      newPassword: ['', [Validators.required]]
    });
  }

  onSubmit(): void {
    if (this.passwordForm.invalid) {
      this.passwordForm.markAllAsTouched();
      Swal.fire({
        position: 'center',
        icon: 'error',
        title: 'Revise los campos',
        text: 'Debe ingresar la contraseña actual y la nueva contraseña.',
        timer: 1800,
        showConfirmButton: false
      });
      return;
    }

    this.loading = true;
    this.service.changePassword({
      currentPassword: this.passwordForm.value.currentPassword,
      newPassword: this.passwordForm.value.newPassword
    }).subscribe({
      next: (response) => {
        this.loading = false;
        if (response?.result) {
          const today = new Date();
          this.logService.insertLogsAsync({
            description: 'Cambio de contraseña:' + this.email,
            user: this.email,
            date: today.toISOString()
          }).subscribe({ next: () => { }, error: () => { } });

          Swal.fire({
            position: 'center',
            icon: 'success',
            title: 'Contraseña actualizada correctamente',
            timer: 1800,
            showConfirmButton: false
          });
          this.passwordForm.reset();
        } else {
          Swal.fire({
            position: 'center',
            icon: 'error',
            title: response?.message || 'No se pudo cambiar la contraseña.',
            timer: 2000,
            showConfirmButton: false
          });
        }
      },
      error: (error) => {
        this.loading = false;
        Swal.fire({
          position: 'center',
          icon: 'error',
          title: error?.error?.message || 'No se pudo cambiar la contraseña.',
          timer: 2000,
          showConfirmButton: false
        });
      }
    });
  }

  onClear(): void {
    this.passwordForm.reset();
  }
}
