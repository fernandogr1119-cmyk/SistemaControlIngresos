export interface NavigationItem {
  id: string;
  title: string;
  type: 'item' | 'collapse' | 'group';
  translate?: string;
  icon?: string;
  hidden?: boolean;
  url?: string;
  classes?: string;
  groupClasses?: string;
  exactMatch?: boolean;
  external?: boolean;
  target?: boolean;
  breadcrumbs?: boolean;
  children?: NavigationItem[];
  link?: string;
  description?: string;
  path?: string;
  moduleKey?: string;
  adminOnly?: boolean;
}

export const NavigationItems: NavigationItem[] = [
  {
    id: 'admin',
    title: 'Administrador',
    type: 'group',
    icon: 'icon-navigation',
    children: [
      {
        id: 'changePassword',
        title: 'Cambiar Contraseña',
        type: 'item',
        url: '/change-password',
        classes: 'nav-item',
        icon: 'lock'
      },
      {
        id: 'consultUsers',
        title: 'Roles y Permisos',
        type: 'item',
        url: '/consult-users',
        classes: 'nav-item',
        icon: 'user-add',
        moduleKey: 'usuarios_roles',
        adminOnly: true
      },
      {
        id: 'consultLogs',
        title: 'Ver Pistas de Auditoría',
        type: 'item',
        url: '/consult-logs',
        classes: 'nav-item',
        icon: 'audit',
        moduleKey: 'bitacora',
        adminOnly: true
      }
    ]
  },
  {
    id: 'dashboard',
    title: 'Dashboard',
    type: 'group',
    icon: 'icon-navigation',
    children: [
      {
        id: 'default',
        title: 'Reportes',
        type: 'item',
        classes: 'nav-item',
        url: '/dashboard/default',
        icon: 'area-chart',
        breadcrumbs: false,
        moduleKey: 'dashboard'
      }
    ]
  },
  {
    id: 'projects',
    title: 'Proyectos',
    type: 'group',
    icon: 'icon-navigation',
    children: [
      {
        id: 'incomeDistribution',
        title: 'Distribución de ingresos',
        type: 'item',
        url: '/consult-income-page',
        classes: 'nav-item',
        icon: 'box-plot',
        moduleKey: 'distribucion_ingresos'
      },
      {
        id: 'incomeTransactions',
        title: 'Transacciones de Ingresos',
        type: 'item',
        url: '/consult-project-page',
        classes: 'nav-item',
        icon: 'stock',
        moduleKey: 'transacciones_ingresos'
      },
      {
        id: 'createProject',
        title: 'Gestionar Proyecto',
        type: 'item',
        url: '/create-project-page',
        classes: 'nav-item',
        icon: 'profile',
        moduleKey: 'proyectos'
      }
    ]
  },
  {
    id: 'offers',
    title: 'Ofertas',
    type: 'group',
    icon: 'icon-navigation',
    children: [
      {
        id: 'consultOffer',
        title: 'Control de Ofertas',
        type: 'item',
        url: '/consult-offer-page',
        classes: 'nav-item',
        icon: 'file-done',
        moduleKey: 'ofertas'
      },
      {
        id: 'consultPublicOffer',
        title: 'Oferta de Sector Público',
        type: 'item',
        url: '/consult-public-offer-page',
        classes: 'nav-item',
        icon: 'bank',
        moduleKey: 'concursos_publicos'
      },
      {
        id: 'consultOfferType',
        title: 'Tipos de Oferta',
        type: 'item',
        url: '/consult-offer-type-page',
        classes: 'nav-item',
        icon: 'tags',
        moduleKey: 'tipos_oferta'
      },
      {
        id: 'consultOfferState',
        title: 'Estados de Oferta',
        type: 'item',
        url: '/consult-offer-state-page',
        classes: 'nav-item',
        icon: 'info-circle',
        moduleKey: 'estados_oferta'
      },
      {
        id: 'consultService',
        title: 'Servicios',
        type: 'item',
        url: '/consult-service-page',
        classes: 'nav-item',
        icon: 'tool',
        moduleKey: 'servicios'
      },
      {
        id: 'consultBidder',
        title: 'Competencia',
        type: 'item',
        url: '/consult-bidder-page',
        classes: 'nav-item',
        icon: 'shop',
        moduleKey: 'competidores'
      },
      {
        id: 'consultSocio',
        title: 'Socios (Firmas)',
        type: 'item',
        url: '/consult-socio-page',
        classes: 'nav-item',
        icon: 'team',
        moduleKey: 'socios'
      },
      {
        id: 'offersReport',
        title: 'Reportes de Ofertas y Concursos',
        type: 'item',
        url: '/offers-report-page',
        classes: 'nav-item',
        icon: 'bar-chart',
        moduleKey: 'reportes_ofertas'
      }
    ]
  },
  {
    id: 'clients',
    title: 'Clientes',
    type: 'group',
    icon: 'icon-navigation',
    children: [
      {
        id: 'consultClients',
        title: 'Gestionar Cliente',
        type: 'item',
        url: '/consult-client-page',
        classes: 'nav-item',
        icon: 'edit',
        moduleKey: 'clientes'
      },
      {
        id: 'consultClientType',
        title: 'Gestionar Tipo de Cliente',
        type: 'item',
        url: '/consult-client-type-page',
        classes: 'nav-item',
        icon: 'edit',
        moduleKey: 'tipos_cliente'
      }
    ]
  },
  {
    id: 'staff',
    title: 'Personal de Proyectos',
    type: 'group',
    icon: 'icon-navigation',
    children: [
      {
        id: 'consultAttendant',
        title: 'Gestionar Personal Proyecto',
        type: 'item',
        url: '/consult-attendant-page',
        classes: 'nav-item',
        icon: 'edit',
        moduleKey: 'personal_proyecto'
      }
    ]
  },
  {
    id: 'workType',
    title: 'Tipo de Trabajo',
    type: 'group',
    icon: 'icon-navigation',
    children: [
      {
        id: 'consultTypeWork',
        title: 'Gestionar Tipo de Trabajo',
        type: 'item',
        url: '/consult-typework',
        classes: 'nav-item',
        icon: 'edit',
        moduleKey: 'tipos_trabajo'
      }
    ]
  }
];
