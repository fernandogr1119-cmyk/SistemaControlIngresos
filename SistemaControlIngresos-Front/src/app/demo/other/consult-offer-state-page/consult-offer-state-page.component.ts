import { Component } from '@angular/core';
import { FormBuilder, FormGroup, ReactiveFormsModule, Validators } from '@angular/forms';
import { FormsModule } from '@angular/forms';
import { SharedModule } from 'src/app/theme/shared/shared.module';
import Swal from 'sweetalert2';

import { NzTableModule, NzTableComponent, NzFilterTriggerComponent } from 'ng-zorro-antd/table';
import { NzDropDownModule } from 'ng-zorro-antd/dropdown';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzSwitchModule } from 'ng-zorro-antd/switch';
import { NzFormModule } from 'ng-zorro-antd/form';

import { AuthService } from '../../authentication/login/authService';
import { LogService } from 'src/app/services/logs-service/log.service';
import { OfferStateService } from 'src/app/services/offer-state-service/offer-state.service';

@Component({
  selector: 'app-consult-offer-state-page',
  standalone: true,
  imports: [SharedModule, NzTableComponent, NzFilterTriggerComponent, NzDropDownModule,
    NzTableModule, NzIconModule, NzButtonModule, NzInputModule, NzSwitchModule,
    FormsModule, NzFormModule, ReactiveFormsModule],
  templateUrl: './consult-offer-state-page.html',
  styleUrls: ['./consult-offer-state-page.component.scss']
})
export default class ConsultOfferStatePageComponent {
  listOfData: any[] = [];
  listOfDisplayData = [...this.listOfData];
  rol = '';
  user = '';
  moduleKey = 'estados_oferta';

  form: FormGroup;
  can(action: 'view' | 'create' | 'edit' | 'delete'): boolean {
    return this.authService.can(this.moduleKey, action);
  }


  constructor(
    private fb: FormBuilder,
    private authService: AuthService,
    private logService: LogService,
    private service: OfferStateService
  ) {
    this.form = this.fb.group({
      name: ['', [Validators.required, Validators.pattern('^[a-zA-Z\\u00C0-\\u00FF\\s]+$')]]
    });

    this.rol = this.authService.getRole();
    this.user = this.authService.getEmail();

    this.service.getAllOfferStates().subscribe(list => {
      this.listOfData = list;
      this.listOfDisplayData = [...this.listOfData];
    });
  }

  onSubmit(): void {
    if (this.form.invalid) {
      Swal.fire({ position: 'center', icon: 'error', title: 'Nombre inválido', showConfirmButton: false, timer: 1500 });
      return;
    }

    this.service.insertOfferStateAsync({ name: this.form.value.name }).subscribe((message) => {
      if (message && message.result === true) {
        Swal.fire({ position: 'center', icon: 'success', title: 'Estado registrado', showConfirmButton: false, timer: 1500 });
        this.logService.insertLogsAsync({
          description: 'Agregar Estado Oferta: ' + this.form.value.name,
          user: this.user,
          date: new Date().toISOString()
        }).subscribe(() => {});
        this.service.getAllOfferStates().subscribe(list => {
          this.listOfData = list;
          this.listOfDisplayData = [...this.listOfData];
        });
        this.form.reset();
      }
    });
  }

  async edit(item: any): Promise<void> {
    Swal.fire({
      title: 'Modificar estado de oferta',
      html: `<input id="swal-name" class="swal2-input" value="${item.name}" placeholder="Nombre">`,
      focusConfirm: false,
      showCancelButton: true,
      confirmButtonText: 'ACEPTAR',
      cancelButtonText: 'CANCELAR',
      preConfirm: () => ({
        name: (document.getElementById('swal-name') as HTMLInputElement).value
      })
    }).then((result) => {
      if (!result.isConfirmed || !result.value) return;

      this.service.updateOfferStateAsync({ id_offer_state: item.id_offer_state, name: result.value.name }).subscribe((message) => {
        if (message && message.result === true) {
          Swal.fire({ icon: 'success', title: 'Actualización exitosa', showConfirmButton: false, timer: 1500 });
          this.service.getAllOfferStates().subscribe(list => {
            this.listOfData = list;
            this.listOfDisplayData = [...this.listOfData];
          });
        }
      });
    });
  }

  toggleStatus(id: number, status: string, name: string): void {
    if (status == "Active") {
      Swal.fire({
        title: "¿Desea deshabilitar este Estado?",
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
            title: "Estado deshabilitado",
            showConfirmButton: false,
            timer: 1500
          });
          this.toggleOfferStateStatusFromService(id, name, "Deshabilitar");
        }
      });
    }
    if (status == "Disabled") {
      Swal.fire({
        title: "¿Desea habilitar este Estado?",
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
            title: "Estado habilitado",
            showConfirmButton: false,
            timer: 1500
          });
          this.toggleOfferStateStatusFromService(id, name, "Habilitar");
        }
      });
    }
    this.service.getAllOfferStates().subscribe(listOfData => {
      this.listOfData = listOfData;
      this.listOfDisplayData = [...this.listOfData];
    });
  }

  toggleOfferStateStatusFromService(id: number, name: string, type: string): void {
    this.service.toggleOfferStateStatus(id).subscribe(
      message => {
        if (message.result == true) {
          const today: Date = new Date();
          this.logService.insertLogsAsync({
            description: type + " Estado Oferta:" + name,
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
        this.service.getAllOfferStates().subscribe(listOfData => {
          this.listOfData = listOfData;
          this.listOfDisplayData = [...this.listOfData];
        });
      });
  }

  searchValue = '';
  visible = false;

  reset(): void {
    this.searchValue = '';
    this.search();
  }

  search(): void {
    this.visible = false;
    this.listOfDisplayData = this.listOfData.filter((item: any) => (item.name ?? '').toLowerCase().includes(this.searchValue.toLowerCase()));
  }
}

