import { Component, ViewEncapsulation } from '@angular/core';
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
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { NzTimePickerModule } from 'ng-zorro-antd/time-picker';
import { NzInputNumberModule } from 'ng-zorro-antd/input-number';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzCheckboxModule } from 'ng-zorro-antd/checkbox';

import { AuthService } from '../../authentication/login/authService';
import { LogService } from 'src/app/services/logs-service/log.service';
import { ClientServiceService } from 'src/app/services/client-service/client-service.service';
import { OfferService } from 'src/app/services/offer-service/offer.service';
import { OfferTypeService } from 'src/app/services/offer-type-service/offer-type.service';
import { OfferStateService } from 'src/app/services/offer-state-service/offer-state.service';
import { ServiceService } from 'src/app/services/service-service/service.service';
import { SocioService } from 'src/app/services/socio-service/socio.service';

interface DataItem {
  id_offer: number;
  client_name: string;
  offer_type_name: string;
  offer_state_name: string;
  id_socio: number | null;
  socio_name: string;
  contact_name: string;
  contact_phone: string;
  contact_email: string;
  honorarios: number;
  period: string;
  observations: string;
  date_entry: string;
}

@Component({
  selector: 'app-consult-offer-page',
  standalone: true,
  imports: [
    SharedModule,
    NzTableComponent,
    NzDropDownModule,
    NzTableModule,
    NzIconModule,
    NzButtonModule,
    NzInputModule,
    NzSwitchModule,
    FormsModule,
    NzFormModule,
    NzDatePickerModule,
    NzTimePickerModule,
    NzInputNumberModule,
    NzSelectModule,
    NzCheckboxModule,
    ReactiveFormsModule
  ],
  templateUrl: './consult-offer-page.html',
  styleUrls: ['./consult-offer-page.component.scss'],
  encapsulation: ViewEncapsulation.None
})
export default class ConsultOfferPageComponent {
  listOfData: any[] = [];
  listOfDisplayData = [...this.listOfData];

  clientList: any[] = [];
  offerTypeList: any[] = [];
  offerStateList: any[] = [];
  socioList: any[] = [];
  serviceList: any[] = [];
  selectedServices: number[] = [];
  rol = '';
  user = '';
  moduleKey = 'ofertas';

  offerForm: FormGroup;

  submitted = false;

  invalido(campo: string): boolean {
    const c = this.offerForm.get(campo);
    return this.submitted && !!c && c.invalid;
  }
  can(action: 'view' | 'create' | 'edit' | 'delete'): boolean {
    return this.authService.can(this.moduleKey, action);
  }


  constructor(
    private fb: FormBuilder,
    private authService: AuthService,
    private logService: LogService,
    private clientService: ClientServiceService,
    private offerService: OfferService,
    private offerTypeService: OfferTypeService,
    private offerStateService: OfferStateService,
    private serviceService: ServiceService,
    private socioService: SocioService
  ) {
    this.offerForm = this.fb.group({
      id_client: [null, Validators.required],
      id_offer_type: [null, Validators.required],
      id_offer_state: [null, Validators.required],
      id_socio: [null],
      contact_name: ['', [Validators.required, Validators.pattern('^[a-zA-Z\\u00C0-\\u00FF\\s]+$')]],
      contact_phone: ['', [Validators.required, Validators.pattern('^[0-9+\\-\\s]+$')]],
      contact_email: ['', [Validators.required, Validators.email]],
      honorarios: [0, [Validators.required, Validators.min(0)]],
      period: ['', Validators.required],
      observations: [''],
      date_entry: [null, Validators.required],
      services: [[], Validators.required]
    });

    this.rol = this.authService.getRole();
    this.user = this.authService.getEmail();

    this.offerService.getAllOffers().subscribe(list => {
      this.listOfData = list;
      this.listOfDisplayData = [...this.listOfData];
      this.listOfFilterCliente = [...new Set(list.map((d: any) => d.client_name ?? ''))];
      this.listOfFilterTipo = [...new Set(list.map((d: any) => d.offer_type_name ?? ''))];
      this.listOfFilterEstado = [...new Set(list.map((d: any) => d.offer_state_name ?? ''))];
      this.listOfFilterContacto = [...new Set(list.map((d: any) => d.contact_name ?? ''))];
      this.listOfFilterPeriodo = [...new Set(list.map((d: any) => d.period ?? ''))];
    });

    this.clientService.getAllClient().subscribe(list => {
      this.clientList = list.filter((item: any) => item.status === 'Active' || item.status === 'Activo');
    });

    this.offerTypeService.getAllOfferTypes().subscribe(list => {
      this.offerTypeList = list;
    });

    this.offerStateService.getAllOfferStates().subscribe(list => {
      this.offerStateList = list;
    });

    this.socioService.getAllSocios().subscribe(list => {
      this.socioList = list.filter((s: any) => s.status === 'Active' || s.status === 'Activo');
    });

    this.serviceService.getAllServices().subscribe(list => {
      this.serviceList = list;
    });
  }

  onSubmit(): void {
    if (this.offerForm.invalid) {
      this.submitted = true;
      this.offerForm.markAllAsTouched();
      Swal.fire({
        position: 'center',
        icon: 'error',
        title: 'Complete todos los campos requeridos.',
        showConfirmButton: false,
        timer: 1500,
        customClass: {
          popup: 'offer-modal offer-modal--error',
          title: 'offer-modal-title',
          htmlContainer: 'offer-modal-body'
        }
      });
      return;
    }

    const payload = {
      id_client: Number(this.offerForm.value.id_client),
      id_offer_type: Number(this.offerForm.value.id_offer_type),
      id_offer_state: Number(this.offerForm.value.id_offer_state),
      id_socio: this.offerForm.value.id_socio ? Number(this.offerForm.value.id_socio) : null,
      contact_name: this.offerForm.value.contact_name,
      contact_phone: this.offerForm.value.contact_phone,
      contact_email: this.offerForm.value.contact_email,
      honorarios: Number(this.offerForm.value.honorarios),
      period: this.offerForm.value.period,
      observations: this.offerForm.value.observations,
      date_entry: this.offerForm.value.date_entry
    };

    this.offerService.insertOfferAsync(payload).subscribe((message) => {
      if (message && message.result === true) {
        const selectedServices = this.offerForm.value.services ?? [];
        this.offerService.getAllOffers().subscribe(list => {
          const createdOffer = list.find((item: any) =>
            item.id_client === payload.id_client &&
            item.contact_name === payload.contact_name &&
            item.contact_email === payload.contact_email
          );

          if (createdOffer && createdOffer.id_offer) {
            this.syncOfferServices(createdOffer.id_offer, selectedServices);
          }
        });

        Swal.fire({
          position: 'center',
          icon: 'success',
          title: '¡Oferta registrada!',
          showConfirmButton: false,
          timer: 1500,
          customClass: {
            popup: 'offer-modal offer-modal--success',
            title: 'offer-modal-title',
            htmlContainer: 'offer-modal-body'
          }
        });

        const today = new Date();
        this.logService.insertLogsAsync({
          description: 'Agregar Oferta: ' + payload.contact_name,
          user: this.user,
          date: today.toISOString()
        }).subscribe(() => {});

        this.offerService.getAllOffers().subscribe(list => {
          this.listOfData = list;
          this.listOfDisplayData = [...this.listOfData];
          this.listOfFilterCliente = [...new Set(list.map((d: any) => d.client_name ?? ''))];
          this.listOfFilterTipo = [...new Set(list.map((d: any) => d.offer_type_name ?? ''))];
          this.listOfFilterEstado = [...new Set(list.map((d: any) => d.offer_state_name ?? ''))];
          this.listOfFilterContacto = [...new Set(list.map((d: any) => d.contact_name ?? ''))];
          this.listOfFilterPeriodo = [...new Set(list.map((d: any) => d.period ?? ''))];
        });

        this.submitted = false;
        this.offerForm.reset({ services: [] });
        return;
      }

      Swal.fire({
        position: 'center',
        icon: 'error',
        title: 'No se pudo guardar la oferta.',
        showConfirmButton: false,
        timer: 1500,
        customClass: {
          popup: 'offer-modal offer-modal--error',
          title: 'offer-modal-title',
          htmlContainer: 'offer-modal-body'
        }
      });
    });
  }

  syncOfferServices(idOffer: number, selectedServices: number[]): void {
    if (!idOffer) {
      return;
    }

    this.offerService.getServicesByOfferId(idOffer).subscribe(existingServices => {
      const existingIds = (existingServices ?? []).map((service: any) => Number(service.id_service));
      const newIds = (selectedServices ?? []).map(Number);
      const toAdd = newIds.filter(id => !existingIds.includes(id));
      const toRemove = existingIds.filter(id => !newIds.includes(id));

      toAdd.forEach(id => {
        this.offerService.insertOfferService({ id_offer: idOffer, id_service: id }).subscribe();
      });

      if (this.authService.can('ofertas', 'delete')) {
        toRemove.forEach(id => {
          this.offerService.deleteOfferService(idOffer, id).subscribe();
        });
      }
    });
  }

  onClear(): void {
    this.submitted = false;
    this.offerForm.reset({ services: [] });
  }

  async editOffer(item: any): Promise<void> {
    const clientOptions = this.clientList.map(c =>
      `<option value="${c.id_client}" ${Number(c.id_client) === Number(item.id_client) ? 'selected' : ''}>${c.name}</option>`
    ).join('');

    const typeOptions = this.offerTypeList.map(t =>
      `<option value="${t.id_offer_type}" ${Number(t.id_offer_type) === Number(item.id_offer_type) ? 'selected' : ''}>${t.name}</option>`
    ).join('');

    const stateOptions = this.offerStateList.map(s =>
      `<option value="${s.id_offer_state}" ${Number(s.id_offer_state) === Number(item.id_offer_state) ? 'selected' : ''}>${s.name}</option>`
    ).join('');

    const socioOptions = `<option value="">Sin Firmar</option>` +
      this.socioList.map(s =>
        `<option value="${s.id_socio}" ${Number(s.id_socio) === Number(item.id_socio) ? 'selected' : ''}>${s.name}</option>`
      ).join('');

    const selectedServiceIds = await new Promise<number[]>((resolve) => {
      this.offerService.getServicesByOfferId(item.id_offer).subscribe((services: any[]) => {
        resolve((services ?? []).map((service: any) => Number(service.id_service)));
      });
    });

    const serviceCheckboxes = this.serviceList.map(service =>
      `<label class="offer-service-checkbox"><input type="checkbox" value="${service.id_service}" class="offer-service-check" ${selectedServiceIds.includes(Number(service.id_service)) ? 'checked' : ''}> ${service.name}</label>`
    ).join('');

    Swal.fire({
      title: 'Modificar Oferta',
      html:
        `<div class="offer-detail-section">` +
          `<div class="offer-detail-section-title">Información General</div>` +
          `<div class="offer-detail-grid">` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Cliente</div><select id="swal-client" class="swal2-input">${clientOptions}</select></div>` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Tipo de oferta</div><select id="swal-type" class="swal2-input">${typeOptions}</select></div>` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Estado</div><select id="swal-state" class="swal2-input">${stateOptions}</select></div>` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Firma</div><select id="swal-socio" class="swal2-input">${socioOptions}</select></div>` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Fecha de ingreso</div><input id="swal-date-entry" class="swal2-input" type="date" value="${item.date_entry ? item.date_entry.split('T')[0] : ''}"></div>` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Honorarios</div><input id="swal-honorarios" class="swal2-input" type="number" value="${item.honorarios ?? 0}" placeholder="Honorarios"></div>` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Período</div><input id="swal-period" class="swal2-input" value="${item.period ?? ''}" placeholder="Periodo"></div>` +
          `</div>` +
        `</div>` +
        `<div class="offer-detail-section">` +
          `<div class="offer-detail-section-title">Contacto</div>` +
          `<div class="offer-detail-grid">` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Nombre</div><input id="swal-contact-name" class="swal2-input" value="${item.contact_name ?? ''}" placeholder="Contacto"></div>` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Teléfono</div><input id="swal-contact-phone" class="swal2-input" value="${item.contact_phone ?? ''}" placeholder="Teléfono"></div>` +
            `<div class="offer-detail-item" style="grid-column: 1 / -1"><div class="offer-detail-label">Correo</div><input id="swal-contact-email" class="swal2-input" value="${item.contact_email ?? ''}" placeholder="Correo"></div>` +
          `</div>` +
        `</div>` +
        `<div class="offer-detail-section">` +
          `<div class="offer-detail-section-title">Observaciones</div>` +
          `<textarea id="swal-observations" class="swal2-textarea">${item.observations ?? ''}</textarea>` +
        `</div>` +
        `<div class="offer-detail-section">` +
          `<div class="offer-detail-section-title">Servicios</div>` +
          `<div class="offer-service-list">${serviceCheckboxes}</div>` +
        `</div>`,
      focusConfirm: false,
      showCancelButton: true,
      confirmButtonText: 'ACEPTAR',
      cancelButtonText: 'CANCELAR',
      customClass: {
        popup: 'offer-modal offer-modal--form',
        title: 'offer-modal-title',
        htmlContainer: 'offer-modal-body',
        confirmButton: 'offer-modal-confirm',
        cancelButton: 'offer-modal-cancel',
        actions: 'offer-modal-actions'
      },
      width: '52rem',
      preConfirm: () => {
        const checkedBoxes = document.querySelectorAll('.offer-service-check:checked');
        const selectedServices = Array.from(checkedBoxes).map(cb => Number((cb as HTMLInputElement).value));

        return {
          id_client: (document.getElementById('swal-client') as HTMLSelectElement).value,
          id_offer_type: (document.getElementById('swal-type') as HTMLSelectElement).value,
          id_offer_state: (document.getElementById('swal-state') as HTMLSelectElement).value,
          id_socio: (document.getElementById('swal-socio') as HTMLSelectElement).value,
          contact_name: (document.getElementById('swal-contact-name') as HTMLInputElement).value,
          contact_phone: (document.getElementById('swal-contact-phone') as HTMLInputElement).value,
          contact_email: (document.getElementById('swal-contact-email') as HTMLInputElement).value,
          honorarios: (document.getElementById('swal-honorarios') as HTMLInputElement).value,
          period: (document.getElementById('swal-period') as HTMLInputElement).value,
          observations: (document.getElementById('swal-observations') as HTMLTextAreaElement).value,
          date_entry: (document.getElementById('swal-date-entry') as HTMLInputElement).value,
          services: selectedServices
        };
      }
    }).then((result) => {
      if (!result.isConfirmed || !result.value) {
        return;
      }

      const payload = {
        id_offer: item.id_offer,
        id_client: Number(result.value.id_client),
        id_offer_type: Number(result.value.id_offer_type),
        id_offer_state: Number(result.value.id_offer_state),
        id_socio: result.value.id_socio ? Number(result.value.id_socio) : null,
        contact_name: result.value.contact_name,
        contact_phone: result.value.contact_phone,
        contact_email: result.value.contact_email,
        honorarios: Number(result.value.honorarios),
        period: result.value.period,
        observations: result.value.observations,
        date_entry: result.value.date_entry
      };

      this.offerService.updateOfferAsync(payload).subscribe((message) => {
        if (message && message.result === true) {
          const selectedServices = result.value.services ?? [];
          this.syncOfferServices(item.id_offer, selectedServices);

          Swal.fire({
            icon: 'success',
            title: 'Oferta actualizada',
            showConfirmButton: false,
            timer: 1500,
            customClass: {
              popup: 'offer-modal offer-modal--success',
              title: 'offer-modal-title',
              htmlContainer: 'offer-modal-body'
            }
          });

          const today = new Date();
          this.logService.insertLogsAsync({
            description: 'Modificar Oferta: ' + payload.contact_name,
            user: this.user,
            date: today.toISOString()
          }).subscribe(() => {});

          this.offerService.getAllOffers().subscribe(list => {
            this.listOfData = list;
            this.listOfDisplayData = [...this.listOfData];
            this.listOfFilterCliente = [...new Set(list.map((d: any) => d.client_name ?? ''))];
            this.listOfFilterTipo = [...new Set(list.map((d: any) => d.offer_type_name ?? ''))];
            this.listOfFilterEstado = [...new Set(list.map((d: any) => d.offer_state_name ?? ''))];
            this.listOfFilterContacto = [...new Set(list.map((d: any) => d.contact_name ?? ''))];
            this.listOfFilterPeriodo = [...new Set(list.map((d: any) => d.period ?? ''))];
          });
        }
      });
    });
  }

  async viewDetails(item: any): Promise<void> {
    const services = await new Promise<any[]>((resolve) => {
      this.offerService.getServicesByOfferId(item.id_offer).subscribe((list: any[]) => {
        resolve(list ?? []);
      });
    });

    const serviceListHtml = services.length > 0
      ? `<ul class="offer-detail-services">${services.map(s => `<li>${s.name}</li>`).join('')}</ul>`
      : `<div class="offer-detail-empty">Sin servicios asignados</div>`;

    const formatDate = (d: any) => {
      if (!d) return 'Sin fecha';
      const date = new Date(d);
      return date.toLocaleDateString('es-CR', { day: '2-digit', month: '2-digit', year: 'numeric' });
    };

    const formatCurrency = (v: any) => {
      return Number(v || 0).toLocaleString('es-CR', { style: 'currency', currency: 'CRC', minimumFractionDigits: 2 });
    };

    Swal.fire({
      title: 'Detalle de Oferta',
      html:
        `<div class="offer-detail-section">` +
          `<div class="offer-detail-section-title">Información General</div>` +
          `<div class="offer-detail-grid">` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Cliente</div><div class="offer-detail-value">${item.client_name ?? ''}</div></div>` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Tipo de oferta</div><div class="offer-detail-value">${item.offer_type_name ?? ''}</div></div>` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Estado</div><div class="offer-detail-value">${item.offer_state_name ?? ''}</div></div>` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Firma</div><div class="offer-detail-value">${item.socio_name || 'Sin Firmar'}</div></div>` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Fecha de ingreso</div><div class="offer-detail-value">${formatDate(item.date_entry)}</div></div>` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Honorarios</div><div class="offer-detail-value">${formatCurrency(item.honorarios)}</div></div>` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Período</div><div class="offer-detail-value">${item.period ?? ''}</div></div>` +
          `</div>` +
        `</div>` +
        `<div class="offer-detail-section">` +
          `<div class="offer-detail-section-title">Contacto</div>` +
          `<div class="offer-detail-grid">` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Nombre</div><div class="offer-detail-value">${item.contact_name ?? ''}</div></div>` +
            `<div class="offer-detail-item"><div class="offer-detail-label">Teléfono</div><div class="offer-detail-value">${item.contact_phone ?? ''}</div></div>` +
            `<div class="offer-detail-item" style="grid-column: 1 / -1"><div class="offer-detail-label">Correo</div><div class="offer-detail-value">${item.contact_email ?? ''}</div></div>` +
          `</div>` +
        `</div>` +
        `<div class="offer-detail-section">` +
          `<div class="offer-detail-section-title">Observaciones</div>` +
          `<div class="offer-detail-value" style="white-space:pre-wrap">${item.observations ?? ''}</div>` +
        `</div>` +
        `<div class="offer-detail-section">` +
          `<div class="offer-detail-section-title">Servicios</div>` +
          serviceListHtml +
        `</div>`,
      confirmButtonText: 'CERRAR',
      customClass: {
        popup: 'offer-modal offer-modal--form',
        title: 'offer-modal-title',
        htmlContainer: 'offer-modal-body',
        confirmButton: 'offer-modal-confirm'
      },
      width: '52rem'
    });
  }

  deleteOffer(id_offer: number): void {
    if (!this.authService.can('ofertas', 'delete')) return;
    Swal.fire({
      title: '¿Desea eliminar esta oferta?',
      icon: 'warning',
      showCancelButton: true,
      confirmButtonText: 'Sí, eliminar',
      cancelButtonText: 'Cancelar',
      customClass: {
        popup: 'offer-modal offer-modal--warning',
        title: 'offer-modal-title',
        htmlContainer: 'offer-modal-body',
        confirmButton: 'offer-modal-confirm',
        cancelButton: 'offer-modal-cancel',
        actions: 'offer-modal-actions'
      },
      width: '26rem'
    }).then((result) => {
      if (!result.isConfirmed) return;

      this.offerService.deleteOfferAsync(id_offer).subscribe((message) => {
        if (message && message.result === true) {
          Swal.fire({
            position: 'center',
            icon: 'success',
            title: 'Oferta eliminada',
            showConfirmButton: false,
            timer: 1500,
            customClass: {
              popup: 'offer-modal offer-modal--success',
              title: 'offer-modal-title',
              htmlContainer: 'offer-modal-body'
            }
          });

          this.offerService.getAllOffers().subscribe(list => {
            this.listOfData = list;
            this.listOfDisplayData = [...this.listOfData];
            this.listOfFilterCliente = [...new Set(list.map((d: any) => d.client_name ?? ''))];
            this.listOfFilterTipo = [...new Set(list.map((d: any) => d.offer_type_name ?? ''))];
            this.listOfFilterEstado = [...new Set(list.map((d: any) => d.offer_state_name ?? ''))];
            this.listOfFilterContacto = [...new Set(list.map((d: any) => d.contact_name ?? ''))];
            this.listOfFilterPeriodo = [...new Set(list.map((d: any) => d.period ?? ''))];
          });
        }
      });
    });
  }

  searchValue = '';
  visible = false;

  filterCliente: string[] = [];
  filterTipo: string[] = [];
  filterEstado: string[] = [];
  filterContacto: string[] = [];
  filterPeriodo: string[] = [];

  visibleCliente = false;
  visibleTipo = false;
  visibleEstado = false;
  visibleContacto = false;
  visiblePeriodo = false;

  listOfFilterCliente: string[] = [];
  listOfFilterTipo: string[] = [];
  listOfFilterEstado: string[] = [];
  listOfFilterContacto: string[] = [];
  listOfFilterPeriodo: string[] = [];

  toggleFilter(filter: string[], value: string): void {
    const idx = filter.indexOf(value);
    if (idx === -1) {
      filter.push(value);
    } else {
      filter.splice(idx, 1);
    }
    this.applyFilters();
  }

  resetFilters(): void {
    this.filterCliente = [];
    this.filterTipo = [];
    this.filterEstado = [];
    this.filterContacto = [];
    this.filterPeriodo = [];
    this.listOfDisplayData = [...this.listOfData];
  }

  applyFilters(): void {
    this.listOfDisplayData = this.listOfData.filter((item: any) => {
      if (this.filterCliente.length && !this.filterCliente.includes(item.client_name)) return false;
      if (this.filterTipo.length && !this.filterTipo.includes(item.offer_type_name)) return false;
      if (this.filterEstado.length && !this.filterEstado.includes(item.offer_state_name)) return false;
      if (this.filterContacto.length && !this.filterContacto.includes(item.contact_name)) return false;
      if (this.filterPeriodo.length && !this.filterPeriodo.includes(item.period)) return false;
      return true;
    });
  }

  reset(): void {
    this.searchValue = '';
    this.listOfDisplayData = [...this.listOfData];
  }

  search(): void {
    this.visible = false;
    this.listOfDisplayData = this.listOfData.filter((item: DataItem) => {
      const searchText = `${item.client_name ?? ''} ${item.contact_name ?? ''} ${item.offer_type_name ?? ''} ${item.offer_state_name ?? ''}`.toLowerCase();
      return searchText.includes(this.searchValue.toLowerCase());
    });
  }
}

