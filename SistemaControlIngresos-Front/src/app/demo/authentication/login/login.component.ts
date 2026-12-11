// angular import
import { Component } from '@angular/core';
import { RouterModule } from '@angular/router';
import { Router } from '@angular/router';
import { FormBuilder, FormGroup, Validators, ReactiveFormsModule } from '@angular/forms';

import { LoginService } from 'src/app/services/login-service/login.service';
import Swal from 'sweetalert2';

import { AuthService } from './authService';
import { LogService } from 'src/app/services/logs-service/log.service';

@Component({
  selector: 'app-login',
  standalone: true,
  imports: [RouterModule, ReactiveFormsModule],
  templateUrl: './login.component.html',
  styleUrls: ['./login.component.scss']
})
export default class LoginComponent {
  // public method
  user = ''
  loginForm: FormGroup;
  constructor(private router: Router, private service: LoginService
    , private fb: FormBuilder, private authService: AuthService,
    private logService: LogService
  ) {
    this.loginForm = this.fb.group({
      email: ['', [Validators.required, Validators.email]],
      password: ['', [Validators.required]]
    });
    if (this.authService.isLoggedIn()) {
      this.router.navigate(['/dashboard/default'], { replaceUrl: true });
    }
  }

  // LOGICA PARA EL INICIO DE SESION
  logIn(): void {
    if (this.loginForm.invalid) return;

    this.service.login({
      email: this.loginForm.value.email,
      password: this.loginForm.value.password
    }).subscribe({
      next: (response) => {
        Swal.fire({
          position: "center",
          icon: "success",
          title: "Credenciales correctas!",
          showConfirmButton: false,
          timer: 1500
        });
        this.authService.login(
          response.job || '',
          response.email || this.loginForm.value.email,
          response.role || '',
          response.permissions || [],
          response.token || ''
        );
        this.finishLogin(response.email || this.loginForm.value.email);
      },
      error: () => {
        Swal.fire({
          position: "center",
          icon: "error",
          title: "Credenciales incorrectas!",
          showConfirmButton: false,
          timer: 1500
        });
      }
    });
  }

  private finishLogin(email: string): void {
    this.user = email;
    const today: Date = new Date();
    const navigate = () => this.router.navigate(['/dashboard/default'], { replaceUrl: true });
    this.logService.insertLogsAsync({
      description: "Ingreso Sistema:" + this.user,
      user: this.user,
      date: today.toISOString()
    }).subscribe({ next: navigate, error: navigate });
  }

  resetForm(): void {
    this.loginForm.reset();
  }
}
