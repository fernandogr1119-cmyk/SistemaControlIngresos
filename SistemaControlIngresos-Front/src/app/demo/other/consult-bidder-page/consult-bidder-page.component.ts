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
import { BidderService } from 'src/app/services/bidder-service/bidder.service';

@Component({
  selector: 'app-consult-bidder-page',
  standalone: true,
  imports: [SharedModule, NzTableComponent, NzDropDownModule,
    NzTableModule, NzIconModule, NzButtonModule, NzInputModule, NzSwitchModule,
    FormsModule, NzFormModule, ReactiveFormsModule],
  templateUrl: './consult-bidder-page.html',
  styleUrls: ['./consult-bidder-page.component.scss']
})
export default class ConsultBidderPageComponent {
  listOfData: any[] = [];
  listOfDisplayData = [...this.listOfData];
  rol = '';
  user = '';
  moduleKey = 'competidores';

  form: FormGroup;
  can(action: 'view' | 'create' | 'edit' | 'delete'): boolean {
    return this.authService.can(this.moduleKey, action);
  }


  constructor(
    private fb: FormBuilder,
    private authService: AuthService,
    private logService: LogService,
    private bidderService: BidderService
  ) {
    this.form = this.fb.group({
      name: ['', [Validators.required, Validators.pattern('^[a-zA-Z\\u00C0-\\u00FF\\s]+$')]]
    });

    this.rol = this.authService.getRole();
    this.user = this.authService.getEmail();

    this.bidderService.getAllBidders().subscribe(list => {
      this.listOfData = list;
      this.listOfDisplayData = [...this.listOfData];
    });
  }

  onSubmit(): void {
    if (this.form.invalid) {
      Swal.fire({ position: 'center', icon: 'error', title: 'Nombre inválido', showConfirmButton: false, timer: 1500 });
      return;
    }

    this.bidderService.insertBidderAsync({ name: this.form.value.name }).subscribe((message) => {
      if (message && message.result === true) {
        Swal.fire({ position: 'center', icon: 'success', title: 'Competencia registrada', showConfirmButton: false, timer: 1500 });
        this.logService.insertLogsAsync({
          description: 'Agregar Competencia: ' + this.form.value.name,
          user: this.user,
          date: new Date().toISOString()
        }).subscribe(() => {});
        this.bidderService.getAllBidders().subscribe(list => {
          this.listOfData = list;
          this.listOfDisplayData = [...this.listOfData];
        });
        this.form.reset();
      }
    });
  }

  async edit(item: any): Promise<void> {
    Swal.fire({
      title: 'Modificar competencia',
      html: `<input id="swal-name" class="swal2-input" value="${item.name ?? ''}" placeholder="Nombre">`,
      focusConfirm: false,
      showCancelButton: true,
      confirmButtonText: 'ACEPTAR',
      cancelButtonText: 'CANCELAR',
      preConfirm: () => ({
        name: (document.getElementById('swal-name') as HTMLInputElement).value
      })
    }).then((result) => {
      if (!result.isConfirmed || !result.value) return;

      this.bidderService.updateBidderAsync({ id_bidder: item.id_bidder, name: result.value.name }).subscribe((message) => {
        if (message && message.result === true) {
          Swal.fire({ icon: 'success', title: 'Actualización exitosa', showConfirmButton: false, timer: 1500 });
          this.bidderService.getAllBidders().subscribe(list => {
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
        title: "¿Desea deshabilitar esta competencia?",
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
            title: "Competencia deshabilitada",
            showConfirmButton: false,
            timer: 1500
          });
          this.toggleBidderStatusFromService(id, name, "Deshabilitar");
        }
      });
    }
    if (status == "Disabled") {
      Swal.fire({
        title: "¿Desea habilitar esta competencia?",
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
            title: "Competencia habilitada",
            showConfirmButton: false,
            timer: 1500
          });
          this.toggleBidderStatusFromService(id, name, "Habilitar");
        }
      });
    }
    this.bidderService.getAllBidders().subscribe(listOfData => {
      this.listOfData = listOfData;
      this.listOfDisplayData = [...this.listOfData];
    });
  }

  toggleBidderStatusFromService(id: number, name: string, type: string): void {
    this.bidderService.toggleBidderStatus(id).subscribe(
      message => {
        if (message.result == true) {
          const today: Date = new Date();
          this.logService.insertLogsAsync({
            description: type + " Competencia:" + name,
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
        this.bidderService.getAllBidders().subscribe(listOfData => {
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

