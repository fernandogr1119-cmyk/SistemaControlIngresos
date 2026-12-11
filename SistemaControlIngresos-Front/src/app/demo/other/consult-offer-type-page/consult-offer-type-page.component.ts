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
import { OfferTypeService } from 'src/app/services/offer-type-service/offer-type.service';

@Component({
  selector: 'app-consult-offer-type-page',
  standalone: true,
  imports: [SharedModule, NzTableComponent, NzFilterTriggerComponent, NzDropDownModule,
    NzTableModule, NzIconModule, NzButtonModule, NzInputModule, NzSwitchModule,
    FormsModule, NzFormModule, ReactiveFormsModule],
  templateUrl: './consult-offer-type-page.html',
  styleUrls: ['./consult-offer-type-page.component.scss']
})
export default class ConsultOfferTypePageComponent {
  listOfData: any[] = [];
  listOfDisplayData = [...this.listOfData];
  rol = '';
  user = '';
  moduleKey = 'tipos_oferta';

  form: FormGroup;
  can(action: 'view' | 'create' | 'edit' | 'delete'): boolean {
    return this.authService.can(this.moduleKey, action);
  }


  constructor(
    private fb: FormBuilder,
    private authService: AuthService,
    private logService: LogService,
    private service: OfferTypeService
  ) {
    this.form = this.fb.group({
      name: ['', [Validators.required, Validators.pattern('^[a-zA-Z\\u00C0-\\u00FF\\s]+$')]]
    });

    this.rol = this.authService.getRole();
    this.user = this.authService.getEmail();

    this.service.getAllOfferTypes().subscribe(list => {
      this.listOfData = list;
      this.listOfDisplayData = [...this.listOfData];
    });
  }

  onSubmit(): void {
    if (this.form.invalid) {
      Swal.fire({ position: 'center', icon: 'error', title: 'Nombre inválido', showConfirmButton: false, timer: 1500 });
      return;
    }

    this.service.insertOfferTypeAsync({ name: this.form.value.name }).subscribe((message) => {
      if (message && message.result === true) {
        Swal.fire({ position: 'center', icon: 'success', title: 'Tipo registrado', showConfirmButton: false, timer: 1500 });
        this.logService.insertLogsAsync({
          description: 'Agregar Tipo Oferta: ' + this.form.value.name,
          user: this.user,
          date: new Date().toISOString()
        }).subscribe(() => {});
        this.service.getAllOfferTypes().subscribe(list => {
          this.listOfData = list;
          this.listOfDisplayData = [...this.listOfData];
        });
        this.form.reset();
      }
    });
  }

  async edit(item: any): Promise<void> {
    Swal.fire({
      title: 'Modificar tipo de oferta',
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

      this.service.updateOfferTypeAsync({ id_offer_type: item.id_offer_type, name: result.value.name }).subscribe((message) => {
        if (message && message.result === true) {
          Swal.fire({ icon: 'success', title: 'Actualización exitosa', showConfirmButton: false, timer: 1500 });
          this.service.getAllOfferTypes().subscribe(list => {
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
        title: "¿Desea deshabilitar este Tipo?",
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
            title: "Tipo deshabilitado",
            showConfirmButton: false,
            timer: 1500
          });
          this.toggleOfferTypeStatusFromService(id, name, "Deshabilitar");
        }
      });
    }
    if (status == "Disabled") {
      Swal.fire({
        title: "¿Desea habilitar este Tipo?",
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
            title: "Tipo habilitado",
            showConfirmButton: false,
            timer: 1500
          });
          this.toggleOfferTypeStatusFromService(id, name, "Habilitar");
        }
      });
    }
    this.service.getAllOfferTypes().subscribe(listOfData => {
      this.listOfData = listOfData;
      this.listOfDisplayData = [...this.listOfData];
    });
  }

  toggleOfferTypeStatusFromService(id: number, name: string, type: string): void {
    this.service.toggleOfferTypeStatus(id).subscribe(
      message => {
        if (message.result == true) {
          const today: Date = new Date();
          this.logService.insertLogsAsync({
            description: type + " Tipo Oferta:" + name,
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
        this.service.getAllOfferTypes().subscribe(listOfData => {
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

