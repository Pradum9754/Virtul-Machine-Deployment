resource "azurerm_resource_group" "PIPE-RG09" {
  name     = "Steps-Pipeline-rg"
  location = "East US"
}

resource "azurerm_storage_account" "PIPESTG09" {
  depends_on               = [azurerm_resource_group.PIPE-RG09]
  name                     = "stepspipelinestg"
  resource_group_name      = "Steps-Pipeline-rg"
  location                 = "East US"
  account_tier             = "Standard"
  account_replication_type = "LRS"
}

resource "azurerm_storage_container" "CONZ1" {
  depends_on            = [azurerm_storage_account.PIPESTG09]
  name                  = "conzenex09"
  storage_account_id    = azurerm_storage_account.PIPESTG09.id
  container_access_type = "private"
}

resource "azurerm_public_ip" "PIZ09" {
  depends_on          = [azurerm_resource_group.PIPE-RG09]
  name                = "pizenex1"
  resource_group_name = "Steps-Pipeline-rg"
  location            = "East US"
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_virtual_network" "VNETZ09" {
  depends_on          = [azurerm_resource_group.PIPE-RG09]
  name                = "vnetzenex1"
  location            = "East US"
  resource_group_name = "Steps-Pipeline-rg"
  address_space       = ["10.0.0.0/16"]
}

resource "azurerm_subnet" "SUBZ09" {
  depends_on           = [azurerm_virtual_network.VNETZ09]
  name                 = "subzenex1"
  resource_group_name  = "Steps-Pipeline-rg"
  virtual_network_name = "vnetzenex1"
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_network_interface" "NICZ06" {
  depends_on          = [azurerm_subnet.SUBZ09]
  name                = "niczenex9"
  location            = "East US"
  resource_group_name = "Steps-Pipeline-rg"

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.SUBZ09.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.PIZ09.id
  }
}

resource "azurerm_network_security_group" "NSGZ09" {
  depends_on          = [azurerm_network_interface.NICZ06]
  name                = "nsgzenex1"
  location            = "East US"
  resource_group_name = "Steps-Pipeline-rg"

  security_rule {
    name                       = "test123"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_network_interface_security_group_association" "NICGAZ09" {
  depends_on                = [azurerm_network_interface.NICZ06, azurerm_network_security_group.NSGZ09]
  network_interface_id      = azurerm_network_interface.NICZ06.id
  network_security_group_id = azurerm_network_security_group.NSGZ09.id
}

resource "azurerm_linux_virtual_machine" "VMZ09" {
  depends_on          = [azurerm_network_interface_security_group_association.NICGAZ09]
  name                = "vmzenex1"
  resource_group_name = "Steps-Pipeline-rg"
  location            = "East US"
  size                = "Standard_F2"
  admin_username      = "Pradum97540"
  admin_password      = "Pradum@975402"
  # admin_ssh_key {
  #   username   = "Pradum97540"
  #   public_key = file("~/.ssh/id_rsa.pub")
  # }
  network_interface_ids = [
    azurerm_network_interface.NICZ06.id
  ]

  disable_password_authentication = false
  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts"
    version   = "latest"
  }
}